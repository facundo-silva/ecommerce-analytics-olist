# Reporte de calidad de datos

Generado el 10/12/2026 con `src/quality_checks.py`.

| # | Chequeo | Tabla | Casos |
|---|---|---|---|
| 1 | Pedidos 'delivered' sin fecha de entrega | orders | 8 |
| 2 | Pedidos con fecha de entrega pero estado distinto de 'delivered' | orders | 6 |
| 3 | Entregados al cliente antes de la compra | orders | 0 |
| 4 | Entregados al transportista antes de la compra | orders | 166 |
| 5 | Pedidos con más de una reseña | order_reviews | 547 |
| 6 | review_id repetidos | order_reviews | 789 |
| 7 | Pagos con método 'not_defined' | order_payments | 3 |
| 8 | Pagos con monto 0 | order_payments | 9 |
| 9 | Pagos con 0 cuotas | order_payments | 2 |
| 10 | Productos sin categoría | products | 610 |
| 11 | Categorías sin traducción al inglés | products | 2 |
| 12 | Pedidos sin ningún producto | orders / order_items | 775 |
| 13 | Conciliación: pagado distinto de productos + flete (diferencia > 1 BRL) | order_items / order_payments | 249 |