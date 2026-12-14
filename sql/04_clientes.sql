-- =============================================================
-- 04_clientes.sql
-- Pregunta de negocio: ¿los clientes vuelven? ¿una mala
-- entrega afecta la satisfacción y la recompra?
-- Base: fact_orders, solo ventas. Cliente = customer_unique_id
-- =============================================================
USE olist;

-- -------------------------------------------------------------
-- C1. ¿Cuántos clientes compran una sola vez y cuántos vuelven?
-- -------------------------------------------------------------
WITH compras_por_cliente AS (
    SELECT customer_unique_id, COUNT(*) AS pedidos
    FROM fact_orders
    WHERE es_venta = 1
    GROUP BY customer_unique_id
)
SELECT
    CASE
        WHEN pedidos = 1 THEN '1 compra'
        WHEN pedidos = 2 THEN '2 compras'
        ELSE '3+ compras'
    END                                               AS tipo_cliente,
    COUNT(*)                                          AS clientes,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS pct_clientes
FROM compras_por_cliente
GROUP BY tipo_cliente
ORDER BY tipo_cliente;

-- -------------------------------------------------------------
-- C2. Los que volvieron: ¿cuánto tardaron en hacer la 2ª compra?
-- -------------------------------------------------------------
WITH compras_ordenadas AS (
    SELECT
        customer_unique_id,
        fecha_compra,
        ROW_NUMBER() OVER (PARTITION BY customer_unique_id
                           ORDER BY fecha_compra) AS numero_compra,
        LAG(fecha_compra) OVER (PARTITION BY customer_unique_id
                                ORDER BY fecha_compra) AS compra_anterior
    FROM fact_orders
    WHERE es_venta = 1
)
SELECT
    CASE
        WHEN DATEDIFF(fecha_compra, compra_anterior) = 0   THEN '1. Mismo día'
        WHEN DATEDIFF(fecha_compra, compra_anterior) <= 30  THEN '2. 1-30 días'
        WHEN DATEDIFF(fecha_compra, compra_anterior) <= 90  THEN '3. 31-90 días'
        WHEN DATEDIFF(fecha_compra, compra_anterior) <= 180 THEN '4. 91-180 días'
        ELSE                                                     '5. Más de 180 días'
    END       AS tiempo_hasta_2da_compra,
    COUNT(*)  AS clientes
FROM compras_ordenadas
WHERE numero_compra = 2
GROUP BY tiempo_hasta_2da_compra
ORDER BY tiempo_hasta_2da_compra;

-- -------------------------------------------------------------
-- C3. Cohortes: de los clientes nuevos de cada mes, ¿qué % volvió
--     a comprar dentro de los 6 meses siguientes?
--     (no cuenta compras del mismo día)
-- -------------------------------------------------------------
WITH primera_compra AS (
    SELECT
        customer_unique_id,
        MIN(fecha_compra) AS fecha_primera,
        MIN(mes_compra)   AS cohorte
    FROM fact_orders
    WHERE es_venta = 1
    GROUP BY customer_unique_id
),
recompra AS (
    SELECT
        p.customer_unique_id,
        p.cohorte,
        MAX(CASE
                WHEN DATEDIFF(f.fecha_compra, p.fecha_primera) >= 1
                 AND f.fecha_compra <= DATE_ADD(p.fecha_primera, INTERVAL 6 MONTH)
                THEN 1 ELSE 0
            END) AS volvio_6_meses
    FROM primera_compra p
    JOIN fact_orders f
      ON f.customer_unique_id = p.customer_unique_id
     AND f.es_venta = 1
    GROUP BY p.customer_unique_id, p.cohorte
)
SELECT
    cohorte,
    COUNT(*)                            AS clientes_nuevos,
    ROUND(100 * AVG(volvio_6_meses), 2) AS pct_volvio_6_meses
FROM recompra
WHERE cohorte BETWEEN '2017-01-01' AND '2018-02-01'
GROUP BY cohorte
ORDER BY cohorte;

-- -------------------------------------------------------------
-- C4. ¿Cómo cambia la puntuación de la reseña según el atraso?
-- -------------------------------------------------------------
SELECT
    CASE
        WHEN dias_atraso <= -10 THEN '1. 10+ días antes'
        WHEN dias_atraso <= -1  THEN '2. 1-9 días antes'
        WHEN dias_atraso = 0    THEN '3. Justo el día prometido'
        WHEN dias_atraso <= 7   THEN '4. 1-7 días tarde'
        WHEN dias_atraso <= 14  THEN '5. 8-14 días tarde'
        ELSE                         '6. 15+ días tarde'
    END                                         AS momento_entrega,
    COUNT(*)                                    AS pedidos,
    ROUND(AVG(review_score), 2)                 AS puntuacion_promedio,
    ROUND(100 * AVG(review_score <= 2), 1)      AS pct_negativas,
    ROUND(100 * AVG(review_score = 5), 1)       AS pct_5_estrellas
FROM fact_orders
WHERE es_venta = 1
  AND dias_atraso IS NOT NULL
  AND review_score IS NOT NULL
GROUP BY momento_entrega
ORDER BY momento_entrega;

-- -------------------------------------------------------------
-- C5. ¿Un cliente cuya PRIMERA compra llegó tarde vuelve menos?
-- -------------------------------------------------------------
WITH compras_ordenadas AS (
    SELECT
        customer_unique_id,
        fecha_compra,
        entrega_tardia,
        ROW_NUMBER() OVER (PARTITION BY customer_unique_id
                           ORDER BY fecha_compra)  AS numero_compra,
        MAX(fecha_compra) OVER (PARTITION BY customer_unique_id) AS ultima_compra
    FROM fact_orders
    WHERE es_venta = 1
)
SELECT
    CASE WHEN entrega_tardia = 1
         THEN 'Primera compra llegó tarde'
         ELSE 'Primera compra llegó a tiempo'
    END                                                         AS experiencia,
    COUNT(*)                                                    AS clientes,
    ROUND(100 * AVG(DATEDIFF(ultima_compra, fecha_compra) >= 1), 2) AS pct_volvio
FROM compras_ordenadas
WHERE numero_compra = 1
  AND entrega_tardia IS NOT NULL
GROUP BY experiencia;