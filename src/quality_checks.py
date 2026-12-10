from datetime import date
from pathlib import Path

from sqlalchemy import text

from db import get_engine

# ---------------------------------------------------------------
# Lista de chequeos: cada uno es una consulta SQL que cuenta
# cuántas filas tienen el problema. Lo ideal es que den 0.
# ---------------------------------------------------------------
CHEQUEOS = [
    # A. Consistencia
    {
        "nombre": "Pedidos 'delivered' sin fecha de entrega",
        "tabla": "orders",
        "sql": """
            SELECT COUNT(*) FROM orders
            WHERE order_status = 'delivered'
              AND order_delivered_customer_date IS NULL
        """,
    },
    {
        "nombre": "Pedidos con fecha de entrega pero estado distinto de 'delivered'",
        "tabla": "orders",
        "sql": """
            SELECT COUNT(*) FROM orders
            WHERE order_status <> 'delivered'
              AND order_delivered_customer_date IS NOT NULL
        """,
    },
    # B. Fechas imposibles
    {
        "nombre": "Entregados al cliente antes de la compra",
        "tabla": "orders",
        "sql": """
            SELECT COUNT(*) FROM orders
            WHERE order_delivered_customer_date < order_purchase_timestamp
        """,
    },
    {
        "nombre": "Entregados al transportista antes de la compra",
        "tabla": "orders",
        "sql": """
            SELECT COUNT(*) FROM orders
            WHERE order_delivered_carrier_date < order_purchase_timestamp
        """,
    },
    # C. Duplicados
    {
        "nombre": "Pedidos con más de una reseña",
        "tabla": "order_reviews",
        "sql": """
            SELECT COUNT(*) FROM (
                SELECT order_id FROM order_reviews
                GROUP BY order_id HAVING COUNT(*) > 1
            ) AS t
        """,
    },
    {
        "nombre": "review_id repetidos",
        "tabla": "order_reviews",
        "sql": """
            SELECT COUNT(*) FROM (
                SELECT review_id FROM order_reviews
                GROUP BY review_id HAVING COUNT(*) > 1
            ) AS t
        """,
    },
    # D. Valores sospechosos
    {
        "nombre": "Pagos con método 'not_defined'",
        "tabla": "order_payments",
        "sql": "SELECT COUNT(*) FROM order_payments WHERE payment_type = 'not_defined'",
    },
    {
        "nombre": "Pagos con monto 0",
        "tabla": "order_payments",
        "sql": "SELECT COUNT(*) FROM order_payments WHERE payment_value = 0",
    },
    {
        "nombre": "Pagos con 0 cuotas",
        "tabla": "order_payments",
        "sql": "SELECT COUNT(*) FROM order_payments WHERE payment_installments = 0",
    },
    {
        "nombre": "Productos sin categoría",
        "tabla": "products",
        "sql": "SELECT COUNT(*) FROM products WHERE product_category_name IS NULL",
    },
    {
        "nombre": "Categorías sin traducción al inglés",
        "tabla": "products",
        "sql": """
            SELECT COUNT(DISTINCT p.product_category_name)
            FROM products p
            LEFT JOIN category_translation t
                   ON p.product_category_name = t.product_category_name
            WHERE p.product_category_name IS NOT NULL
              AND t.product_category_name IS NULL
        """,
    },
    # E. Integridad entre tablas
    {
        "nombre": "Pedidos sin ningún producto",
        "tabla": "orders / order_items",
        "sql": """
            SELECT COUNT(*) FROM orders o
            LEFT JOIN order_items oi ON o.order_id = oi.order_id
            WHERE oi.order_id IS NULL
        """,
    },
    {
        "nombre": "Conciliación: pagado distinto de productos + flete (diferencia > 1 BRL)",
        "tabla": "order_items / order_payments",
        "sql": """
            WITH items AS (
                SELECT order_id, SUM(price + freight_value) AS total_items
                FROM order_items GROUP BY order_id
            ),
            pagos AS (
                SELECT order_id, SUM(payment_value) AS total_pagado
                FROM order_payments GROUP BY order_id
            )
            SELECT COUNT(*)
            FROM items i
            JOIN pagos p ON i.order_id = p.order_id
            WHERE ABS(i.total_items - p.total_pagado) > 1
        """,
    },
]


def main():
    engine = get_engine()
    resultados = []

    # 1. Ejecutar cada chequeo y mostrar el resultado
    with engine.connect() as conn:
        for chequeo in CHEQUEOS:
            casos = conn.execute(text(chequeo["sql"])).scalar()
            resultados.append((chequeo, casos))
            icono = "✅" if casos == 0 else "⚠️"
            print(f"{icono} {chequeo['nombre']}: {casos:,}")

    # 2. Guardar el reporte en Markdown
    lineas = [
        "# Reporte de calidad de datos",
        "",
        f"Generado el {date.today():%d/%m/%Y} con `src/quality_checks.py`.",
        "",
        "| # | Chequeo | Tabla | Casos |",
        "|---|---|---|---|",
    ]
    for i, (chequeo, casos) in enumerate(resultados, start=1):
        lineas.append(f"| {i} | {chequeo['nombre']} | {chequeo['tabla']} | {casos:,} |")

    Path("docs/reporte_calidad.md").write_text("\n".join(lineas), encoding="utf-8")
    print("\n📄 Reporte guardado en docs/reporte_calidad.md")


if __name__ == "__main__":
    main()
