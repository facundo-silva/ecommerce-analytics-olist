-- =============================================================
-- 01_staging.sql
-- Vistas limpias según docs/decisiones_calidad.md
-- =============================================================
USE olist;

-- -------------------------------------------------------------
-- stg_orders: pedidos + datos del cliente + banderas de validez
-- -------------------------------------------------------------
CREATE OR REPLACE VIEW stg_orders AS
SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_state,
    c.customer_city,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    -- Decisiones 1 y 2: sirve para logística solo si se entregó y tiene fecha
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL THEN 1
        ELSE 0
    END AS valido_logistica,
    -- Decisión 4: el despacho no puede ser anterior a la compra
    CASE
        WHEN o.order_delivered_carrier_date >= o.order_purchase_timestamp THEN 1
        ELSE 0
    END AS valido_despacho
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;
-- -------------------------------------------------------------
-- stg_order_items: productos vendidos + categoría en inglés + vendedor
-- -------------------------------------------------------------
CREATE OR REPLACE VIEW stg_order_items AS
SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    s.seller_state,
    oi.price,
    oi.freight_value,
    -- Decisiones 10 y 11: traducir categorías; sin categoría -> 'sin_categoria'
    COALESCE(
        t.product_category_name_english,
        CASE p.product_category_name
            WHEN 'pc_gamer' THEN 'pc_gamer'
            WHEN 'portateis_cozinha_e_preparadores_de_alimentos'
                 THEN 'portable_kitchen_food_preparers'
        END,
        'sin_categoria'
    ) AS categoria
FROM order_items oi
LEFT JOIN products p             ON oi.product_id = p.product_id
LEFT JOIN sellers s              ON oi.seller_id = s.seller_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name;
-- -------------------------------------------------------------
-- stg_payments: pagos con cuotas corregidas y bandera de método válido
-- -------------------------------------------------------------
CREATE OR REPLACE VIEW stg_payments AS
SELECT
    order_id,
    payment_sequential,
    payment_type,
    -- Decisión 9: 0 cuotas -> 1 cuota
    GREATEST(payment_installments, 1) AS payment_installments,
    payment_value,
    -- Decisiones 7 y 8: no contar en el análisis por método
    CASE
        WHEN payment_type = 'not_defined' OR payment_value = 0 THEN 0
        ELSE 1
    END AS valido_metodo
FROM order_payments;
-- -------------------------------------------------------------
-- stg_reviews: una sola reseña por pedido (la respondida más recientemente)
-- -------------------------------------------------------------
CREATE OR REPLACE VIEW stg_reviews AS
SELECT order_id, review_score, review_answer_timestamp
FROM (
    SELECT
        order_id,
        review_score,
        review_answer_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_answer_timestamp DESC
        ) AS orden
    FROM order_reviews
) r
-- Decisión 5: quedarse con la más reciente
WHERE orden = 1;
-- -------------------------------------------------------------
-- fact_orders: UNA FILA POR PEDIDO, lista para analizar
-- Productos y pagos se resumen por separado ANTES de unirlos
-- (evita multiplicar filas: 3 productos x 2 pagos = 6 filas)
-- -------------------------------------------------------------
CREATE OR REPLACE VIEW fact_orders AS
WITH items AS (
    SELECT
        order_id,
        COUNT(*)                  AS cantidad_productos,
        ROUND (SUM(price, 2))                AS valor_productos,
        ROUND (SUM(freight_value), 2)        AS valor_flete,
        ROUND (SUM(price + freight_value),2) AS valor_venta
    FROM stg_order_items
    GROUP BY order_id
),
pagos AS (
    SELECT
        order_id,
        ROUND(SUM(payment_value), 2) AS total_cobrado,
        MAX(payment_installments) AS cuotas,
        COUNT(*)                  AS cantidad_pagos
    FROM stg_payments
    GROUP BY order_id
),
metodo AS (
    -- Método principal = el que pagó el mayor monto del pedido
    SELECT order_id, payment_type AS metodo_principal
    FROM (
        SELECT
            order_id,
            payment_type,
            ROW_NUMBER() OVER (
                PARTITION BY order_id
                ORDER BY payment_value DESC
            ) AS orden
        FROM stg_payments
        WHERE valido_metodo = 1
    ) x
    WHERE orden = 1
)
SELECT
    o.order_id,
    o.customer_unique_id,
    o.customer_state,
    o.order_status,
    o.order_purchase_timestamp AS fecha_compra,
    CAST(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS DATE) AS mes_compra,

    -- Ventas (decisión 13: valor de venta = productos + flete)
    i.cantidad_productos,
    i.valor_productos,
    i.valor_flete,
    i.valor_venta,

    -- Pagos
    p.total_cobrado,
    ROUND(p.total_cobrado - i.valor_venta, 2) AS diferencia_cobro,
    p.cuotas,
    p.cantidad_pagos,
    m.metodo_principal,

    -- Logística (solo pedidos válidos; el resto queda vacío)
    CASE WHEN o.valido_logistica = 1
         THEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)
    END AS dias_entrega,
    CASE WHEN o.valido_logistica = 1
         THEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date)
    END AS dias_atraso,
    CASE WHEN o.valido_logistica = 1
         THEN IF(DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date), 1, 0)
    END AS entrega_tardia,

    -- Satisfacción
    r.review_score,

    -- Decisión 2: los cancelados no cuentan como venta
    CASE WHEN o.order_status = 'canceled' THEN 0 ELSE 1 END AS es_venta

FROM stg_orders o
JOIN items i       ON o.order_id = i.order_id   -- decisión 12: sin productos = fuera
LEFT JOIN pagos p  ON o.order_id = p.order_id
LEFT JOIN metodo m ON o.order_id = m.order_id
LEFT JOIN stg_reviews r ON o.order_id = r.order_id;
