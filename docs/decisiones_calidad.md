# Decisiones de calidad de datos

Resultados de `src/quality_checks.py` e investigación en MySQL. Las correcciones se aplican en el Paso 4 (vistas limpias en SQL); los datos originales no se modifican.

| # | Problema | Casos | Hallazgo | Decisión |
|---|---|---|---|---|
| 1 | Pedidos 'delivered' sin fecha de entrega | 8 | Casos aislados | Excluir solo del análisis de logística |
| 2 | Fecha de entrega con estado distinto de 'delivered' | 6 | Los 6 son 'canceled': entregados y luego cancelados | Tratar como cancelados: fuera de ventas y logística |
| 3 | Entregados al cliente antes de la compra | 0 | Sin problemas | — |
| 4 | Entregados al transportista antes de la compra | 166 | Errores de registro del vendedor | Excluir solo de la métrica de despacho del vendedor |
| 5 | Pedidos con más de una reseña | 547 | — | Quedarse con la respuesta más reciente |
| 6 | review_id repetidos | 789 | Una misma reseña asignada a varios pedidos | Trabajar por pedido, no por reseña |
| 7 | Pagos 'not_defined' | 3 | Son los mismos 3 pagos con monto 0 | Excluir de los conteos por método; sin impacto en montos |
| 8 | Pagos con monto 0 | 9 | 6 vouchers y 3 'not_defined' | Excluir de los conteos por método; sin impacto en montos |
| 9 | Pagos con 0 cuotas | 2 | Valor imposible | Corregir a 1 cuota |
| 10 | Productos sin categoría | 610 | — | Marcar como 'sin_categoria' |
| 11 | Categorías sin traducción | 2 | pc_gamer y portateis_cozinha_e_preparadores_de_alimentos | Traducir a mano: 'pc_gamer' y 'portable_kitchen_food_preparers' |
| 12 | Pedidos sin productos | 775 | 767 'unavailable' o 'canceled'; 8 con otros estados | Excluir de ventas |
| 13 | Pagado distinto de productos + flete (> 1 BRL) | 249 | 93% pagó de más; 6,3 cuotas promedio; diferencia promedio de 13,10 BRL | No es error: probables intereses por financiación. Usar productos + flete como valor de venta y documentar como hallazgo |

## Hallazgo destacado
Las diferencias de conciliación se concentran en compras financiadas en muchas cuotas y casi siempre a favor del vendedor, lo que sugiere un recargo por financiación. Se profundiza en el análisis de pagos (Paso 5).