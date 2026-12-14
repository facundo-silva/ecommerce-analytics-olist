# Hallazgos del análisis

## Pagos y ventas
Período analizado: enero 2017 a agosto 2018 (los meses de 2016 y septiembre 2018 están incompletos en el dataset).

1. **Medios de pago:** la tarjeta de crédito concentra el 75,5% de los pedidos y el 78,5% de las ventas, con el ticket más alto (166,62 BRL). El boleto (pago en efectivo) representa casi el 20% de los pedidos.
2. **Cuotas:** el ticket promedio con tarjeta pasa de 100,78 BRL en 1 cuota a 334 BRL en 7-10 cuotas. Las cuotas permiten compras más grandes.
3. **Recargo por financiación:** casi todas las cuotas son sin interés para el cliente. Solo el 0,3% de los pedidos pagó un recargo, que crece con las cuotas: de 5,4% (1 cuota) a 16,9% (11 o más).
4. **Evolución:** las ventas de enero-agosto crecieron 140% entre 2017 y 2018 (de 3,57 a 8,59 millones de BRL), impulsadas por la cantidad de pedidos; el ticket se mantuvo entre 146 y 175 BRL. Pico en noviembre de 2017 (Black Friday, +53%). En 2018 las ventas se estabilizaron en torno a 1,1 millones de BRL mensuales.
5. **Categorías:** health_beauty lidera en ventas (1,26 millones de BRL). bed_bath_table tiene más pedidos pero ticket bajo (~110 BRL); watches_gifts es segunda en ventas con 36% menos pedidos gracias a un ticket de ~214 BRL.

## Logística
Base: 96.470 pedidos entregados con fechas válidas.

1. **Plazos inflados:** Olist promete en promedio 24,4 días pero entrega en 12,5. Por eso solo el 6,8% llega tarde; un plazo tan largo podría desalentar compras.
2. **Geografía:** el Nordeste concentra los mayores atrasos (Alagoas 21,4%, Maranhão 17,4%). São Paulo es el mejor (8,7 días, 4,5%). Río de Janeiro es la anomalía más costosa: 12,1% de atrasos sobre 12.350 pedidos pese a estar cerca de los vendedores. Estados muy remotos como Amazonas tienen pocos atrasos (2,8%) porque se les promete más plazo.
3. **Evolución:** el Black Friday de 2017 triplicó los atrasos (de ~4% a 12,4%), pero el peor momento fue febrero-marzo de 2018 (14% y 19%) sin un pico de ventas que lo explique. Desde abril de 2018 la logística mejoró: 7,7 días promedio en agosto.
4. **Causa del atraso:** el 87% de la demora adicional ocurre en el transporte. En entregas tardías el transporte pasa de 7,9 a 27,9 días, mientras que el despacho del vendedor solo sube de 3 a 6 días.
5. **Vendedores:** los peores superan el 30% de atrasos (casi 5 veces el promedio), con pocos pedidos. Por impacto total, el prioritario es un vendedor de Maranhão con 389 pedidos y 19% de atrasos (~74 clientes afectados).

## Clientes
Base: 94.989 clientes únicos (customer_unique_id).

1. **Recompra muy baja:** el 96,96% compra una sola vez. Solo el 3,04% vuelve, y si se excluyen las segundas compras del mismo día (probables pedidos divididos), la recompra real es del 2,1%.
2. **Tiempo hasta volver:** de las 2.887 segundas compras, el 30% ocurrió el mismo día y el 51% dentro de los 30 días.
3. **Cohortes:** la retención a 6 meses subió de 1,7% (enero 2017) a 2,6% (septiembre 2017) y luego cayó a 1,7-1,9%. La cohorte de Black Friday, la más grande (7.188 clientes), retuvo solo 1,84%. Hipótesis: las cohortes de octubre 2017 a febrero 2018 coincidieron con la peor etapa logística.
4. **Atraso y satisfacción:** la puntuación cae de 4,03 (entrega justo a tiempo) a 2,71 con 1-7 días de atraso, y las reseñas negativas pasan de 12,4% a 49,4%. Con 8 o más días de atraso, ~80% son negativas. Llegar con 10+ días de anticipación eleva la puntuación a 4,32.
5. **Atraso y recompra:** los clientes cuya primera compra llegó tarde vuelven un 27% menos (1,62% contra 2,21%), unos 37 clientes perdidos. Validarlo con un test estadístico sería una mejora posible.

## Conclusión general
Los problemas de transporte (87% del atraso) generan entregas tardías, que disparan las reseñas negativas y reducen la recompra en un negocio donde solo 2-3% de los clientes vuelve. La prioridad es mejorar los transportistas en Río de Janeiro y el Nordeste. Los plazos conservadores protegen la satisfacción (entregar antes mejora la puntuación), pero podrían estar frenando ventas.