# Diccionario de datos

Fuente: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). Pedidos realizados entre 2016 y 2018 en Brasil. Los montos están en reales brasileños (BRL).

## customers
Filas: 99,441. Una fila por cada `customer_id`; como ese identificador cambia en cada compra, en la práctica hay una fila por pedido.

| Columna | Tipo | Nulos | Descripción |
|---|---|---|---|
| customer_id | texto | 0 | Identificador del cliente en un pedido. Cambia en cada compra; se une con `orders.customer_id` |
| customer_unique_id | texto | 0 | Identificador único de la persona. Se repite si el mismo cliente compró varias veces; se usa para medir recompra |
| customer_zip_code_prefix | número entero | 0 | Primeros 5 dígitos del código postal (CEP) del cliente |
| customer_city | texto | 0 | Ciudad del cliente |
| customer_state | texto | 0 | Estado del cliente, en sigla de 2 letras (por ejemplo, SP = São Paulo) |

## geolocation
Filas: 1,000,163. Coordenadas asociadas a cada prefijo de código postal. Un mismo prefijo aparece muchas veces. No se usa en el análisis principal.

| Columna | Tipo | Nulos | Descripción |
|---|---|---|---|
| geolocation_zip_code_prefix | número entero | 0 | Primeros 5 dígitos del código postal |
| geolocation_lat | número decimal | 0 | Latitud |
| geolocation_lng | número decimal | 0 | Longitud |
| geolocation_city | texto | 0 | Ciudad |
| geolocation_state | texto | 0 | Estado, en sigla de 2 letras |

## orders
Filas: 99,441. Una fila por pedido. Es la tabla central: las demás se conectan a ella.

| Columna | Tipo | Nulos | Descripción |
|---|---|---|---|
| order_id | texto | 0 | Identificador único del pedido |
| customer_id | texto | 0 | Cliente del pedido; se une con `customers.customer_id` |
| order_status | texto | 0 | Estado del pedido: delivered, shipped, canceled, invoiced, processing, unavailable, approved o created |
| order_purchase_timestamp | texto | 0 | Fecha y hora de la compra |
| order_approved_at | texto | 160 | Fecha y hora en que se aprobó el pago. Vacío si el pago nunca se aprobó |
| order_delivered_carrier_date | texto | 1,783 | Fecha en que el vendedor entregó el paquete al transportista. Vacío si no llegó a despacharse |
| order_delivered_customer_date | texto | 2,965 | Fecha en que el cliente recibió el pedido. Vacío si no se entregó (cancelado, en camino, etc.) |
| order_estimated_delivery_date | texto | 0 | Fecha de entrega prometida al cliente al momento de la compra |

## order_items
Filas: 112,650. Una fila por cada producto dentro de un pedido. Un pedido con 3 productos tiene 3 filas.

| Columna | Tipo | Nulos | Descripción |
|---|---|---|---|
| order_id | texto | 0 | Pedido al que pertenece el producto; se une con `orders.order_id` |
| order_item_id | número entero | 0 | Número correlativo del producto dentro del pedido (1, 2, 3...) |
| product_id | texto | 0 | Producto vendido; se une con `products.product_id` |
| seller_id | texto | 0 | Vendedor del producto; se une con `sellers.seller_id` |
| shipping_limit_date | texto | 0 | Fecha límite para que el vendedor entregue el producto al transportista |
| price | número decimal | 0 | Precio del producto, en BRL |
| freight_value | número decimal | 0 | Costo del flete de ese producto, en BRL. Si el pedido tiene varios productos, el flete total se reparte entre ellos |

## order_payments
Filas: 103,886. Una fila por cada forma de pago usada en un pedido. Un pedido pagado con tarjeta y voucher tiene 2 filas.

| Columna | Tipo | Nulos | Descripción |
|---|---|---|---|
| order_id | texto | 0 | Pedido pagado; se une con `orders.order_id` |
| payment_sequential | número entero | 0 | Número de orden del pago dentro del pedido (1, 2, 3...) |
| payment_type | texto | 0 | Método de pago: credit_card, boleto (comprobante que se paga en banco o comercio), voucher, debit_card o not_defined |
| payment_installments | número entero | 0 | Cantidad de cuotas elegidas |
| payment_value | número decimal | 0 | Monto pagado con ese método, en BRL |

## order_reviews
Filas: 99,224. Una fila por reseña. La mayoría de los pedidos tiene una sola, pero hay casos con más de una.

| Columna | Tipo | Nulos | Descripción |
|---|---|---|---|
| review_id | texto | 0 | Identificador de la reseña |
| order_id | texto | 0 | Pedido reseñado; se une con `orders.order_id` |
| review_score | número entero | 0 | Puntuación de satisfacción del cliente, de 1 (peor) a 5 (mejor) |
| review_comment_title | texto | 87,656 | Título del comentario. Opcional, por eso tiene muchos vacíos |
| review_comment_message | texto | 58,247 | Texto del comentario, en portugués. Opcional |
| review_creation_date | texto | 0 | Fecha en que se le envió la encuesta de satisfacción al cliente |
| review_answer_timestamp | texto | 0 | Fecha y hora en que el cliente respondió la encuesta |

## products
Filas: 32,951. Una fila por producto.

| Columna | Tipo | Nulos | Descripción |
|---|---|---|---|
| product_id | texto | 0 | Identificador único del producto |
| product_category_name | texto | 610 | Categoría del producto, en portugués. Se traduce con `product_category_name_translation` |
| product_name_lenght | número decimal | 610 | Cantidad de caracteres del nombre del producto (el error de ortografía viene del dataset original) |
| product_description_lenght | número decimal | 610 | Cantidad de caracteres de la descripción del producto |
| product_photos_qty | número decimal | 610 | Cantidad de fotos publicadas del producto |
| product_weight_g | número decimal | 2 | Peso del producto, en gramos |
| product_length_cm | número decimal | 2 | Largo del producto, en centímetros |
| product_height_cm | número decimal | 2 | Alto del producto, en centímetros |
| product_width_cm | número decimal | 2 | Ancho del producto, en centímetros |

## sellers
Filas: 3,095. Una fila por vendedor del marketplace.

| Columna | Tipo | Nulos | Descripción |
|---|---|---|---|
| seller_id | texto | 0 | Identificador único del vendedor |
| seller_zip_code_prefix | número entero | 0 | Primeros 5 dígitos del código postal del vendedor |
| seller_city | texto | 0 | Ciudad del vendedor |
| seller_state | texto | 0 | Estado del vendedor, en sigla de 2 letras |

## product_category_name_translation
Filas: 71. Tabla auxiliar para traducir las categorías.

| Columna | Tipo | Nulos | Descripción |
|---|---|---|---|
| product_category_name | texto | 0 | Nombre de la categoría en portugués; se une con `products.product_category_name` |
| product_category_name_english | texto | 0 | Nombre de la categoría en inglés |