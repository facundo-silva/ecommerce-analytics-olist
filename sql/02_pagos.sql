-- =============================================================
-- 02_pagos.sql
-- Pregunta de negocio: ¿cómo pagan los clientes y qué impacto
-- tiene la financiación en cuotas?
-- Base: fact_orders, solo ventas (es_venta = 1)
-- =============================================================
USE olist;

-- -------------------------------------------------------------
-- P1. ¿Qué métodos de pago se usan y cuánto vende cada uno?
-- -------------------------------------------------------------
SELECT
    metodo_principal,
    COUNT(*)                                                   AS pedidos,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)           AS pct_pedidos,
    ROUND(SUM(valor_venta), 2)                                 AS ventas,
    ROUND(100 * SUM(valor_venta) / SUM(SUM(valor_venta)) OVER (), 1) AS pct_ventas,
    ROUND(AVG(valor_venta), 2)                                 AS ticket_promedio
FROM fact_orders
WHERE es_venta = 1
  AND metodo_principal IS NOT NULL
GROUP BY metodo_principal
ORDER BY pedidos DESC;

-- -------------------------------------------------------------
-- P2. Con tarjeta de crédito: ¿cómo cambian el ticket y el
--     recargo por financiación según la cantidad de cuotas?
-- -------------------------------------------------------------
SELECT
    CASE
        WHEN cuotas = 1              THEN '01 cuota'
        WHEN cuotas BETWEEN 2 AND 3  THEN '02-03 cuotas'
        WHEN cuotas BETWEEN 4 AND 6  THEN '04-06 cuotas'
        WHEN cuotas BETWEEN 7 AND 10 THEN '07-10 cuotas'
        ELSE                              '11+ cuotas'
    END                                              AS tramo_cuotas,
    COUNT(*)                                         AS pedidos,
    ROUND(AVG(valor_venta), 2)                       AS ticket_promedio,
    ROUND(100 * AVG(diferencia_cobro > 1), 1)        AS pct_con_recargo,
    ROUND(100 * AVG(CASE WHEN diferencia_cobro > 1
                         THEN diferencia_cobro / valor_venta END), 1) AS recargo_promedio_pct
FROM fact_orders
WHERE es_venta = 1
  AND metodo_principal = 'credit_card'
GROUP BY tramo_cuotas
ORDER BY tramo_cuotas;

-- -------------------------------------------------------------
-- P3. ¿Cómo evolucionaron las ventas mes a mes?
-- -------------------------------------------------------------
WITH mensual AS (
    SELECT
        mes_compra,
        COUNT(*)                   AS pedidos,
        ROUND(SUM(valor_venta), 2) AS ventas
    FROM fact_orders
    WHERE es_venta = 1
        AND mes_compra BETWEEN '2017-01-01' AND '2018-08-01'
    GROUP BY mes_compra
)
SELECT
    mes_compra,
    pedidos,
    ventas,
    ROUND(ventas / pedidos, 2) AS ticket_promedio,
    ROUND(100 * (ventas - LAG(ventas) OVER (ORDER BY mes_compra))
              / LAG(ventas) OVER (ORDER BY mes_compra), 1) AS crecimiento_pct
FROM mensual
ORDER BY mes_compra;

-- -------------------------------------------------------------
-- P4. ¿Cuáles son las 10 categorías que más venden?
-- -------------------------------------------------------------
SELECT
    i.categoria,
    COUNT(DISTINCT i.order_id)                   AS pedidos,
    ROUND(SUM(i.price), 2)                       AS ventas_productos,
    RANK() OVER (ORDER BY SUM(i.price) DESC)     AS ranking
FROM stg_order_items i
JOIN fact_orders f ON i.order_id = f.order_id
WHERE f.es_venta = 1
GROUP BY i.categoria
ORDER BY ranking
LIMIT 10;