-- =============================================================
-- 03_logistica.sql
-- Pregunta de negocio: ¿se cumplen los plazos de entrega?
-- ¿dónde y por qué se atrasan los pedidos?
-- Base: fact_orders, solo ventas entregadas con fecha válida
-- =============================================================
USE olist;

-- -------------------------------------------------------------
-- L1. Panorama general: ¿cuánto tardan los pedidos y cuántos
--     llegan tarde?
-- -------------------------------------------------------------
SELECT
    COUNT(*)                                        AS pedidos_entregados,
    ROUND(AVG(dias_entrega), 1)                     AS dias_entrega_promedio,
    ROUND(AVG(dias_entrega - dias_atraso), 1)       AS dias_prometidos_promedio,
    ROUND(100 * AVG(entrega_tardia), 1)             AS pct_tardias,
    ROUND(AVG(CASE WHEN entrega_tardia = 1
                   THEN dias_atraso END), 1)        AS dias_atraso_promedio_tardias
FROM fact_orders
WHERE es_venta = 1
  AND dias_entrega IS NOT NULL;

-- -------------------------------------------------------------
-- L2. ¿En qué estados de Brasil se entregan peor los pedidos?
-- -------------------------------------------------------------
SELECT
    customer_state                          AS estado,
    COUNT(*)                                AS pedidos,
    ROUND(AVG(dias_entrega), 1)             AS dias_entrega_promedio,
    ROUND(100 * AVG(entrega_tardia), 1)     AS pct_tardias
FROM fact_orders
WHERE es_venta = 1
  AND dias_entrega IS NOT NULL
GROUP BY customer_state
HAVING COUNT(*) >= 100
ORDER BY pct_tardias DESC;

-- -------------------------------------------------------------
-- L3. ¿Cómo evolucionaron los atrasos mes a mes?
--     (¿el pico de Black Friday afectó la logística?)
-- -------------------------------------------------------------
SELECT
    mes_compra,
    COUNT(*)                                AS pedidos_entregados,
    ROUND(AVG(dias_entrega), 1)             AS dias_entrega_promedio,
    ROUND(100 * AVG(entrega_tardia), 1)     AS pct_tardias
FROM fact_orders
WHERE es_venta = 1
  AND dias_entrega IS NOT NULL
  AND mes_compra BETWEEN '2017-01-01' AND '2018-08-01'
GROUP BY mes_compra
ORDER BY mes_compra;

-- -------------------------------------------------------------
-- L4. ¿Quién causa los atrasos: el vendedor (despacho) o el
--     transporte? Comparamos entregas tardías vs a tiempo
-- -------------------------------------------------------------
SELECT
    CASE WHEN f.entrega_tardia = 1 THEN 'Tardía' ELSE 'A tiempo' END AS tipo_entrega,
    COUNT(*) AS pedidos,
    ROUND(AVG(DATEDIFF(o.order_delivered_carrier_date,
                       o.order_purchase_timestamp)), 1)     AS dias_despacho_vendedor,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date,
                       o.order_delivered_carrier_date)), 1) AS dias_transporte
FROM fact_orders f
JOIN stg_orders o ON f.order_id = o.order_id
WHERE f.es_venta = 1
  AND f.dias_entrega IS NOT NULL
  AND o.valido_despacho = 1          -- decisión 4 del Paso 3
GROUP BY tipo_entrega;

-- -------------------------------------------------------------
-- L5. ¿Qué vendedores tienen más entregas tardías?
--     (solo vendedores con al menos 30 pedidos entregados)
-- -------------------------------------------------------------
WITH pedidos_vendedor AS (
    SELECT DISTINCT
        i.seller_id,
        i.seller_state,
        f.order_id,
        f.entrega_tardia
    FROM stg_order_items i
    JOIN fact_orders f ON i.order_id = f.order_id
    WHERE f.es_venta = 1
      AND f.dias_entrega IS NOT NULL
)
SELECT
    seller_id,
    seller_state                                    AS estado_vendedor,
    COUNT(*)                                        AS pedidos,
    ROUND(100 * AVG(entrega_tardia), 1)             AS pct_tardias,
    RANK() OVER (ORDER BY AVG(entrega_tardia) DESC) AS ranking
FROM pedidos_vendedor
GROUP BY seller_id, seller_state
HAVING COUNT(*) >= 30
ORDER BY ranking
LIMIT 15;