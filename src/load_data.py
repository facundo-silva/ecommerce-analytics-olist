import time
from pathlib import Path

import pandas as pd
from pandas.api.types import is_object_dtype, is_string_dtype
from sqlalchemy import text, types

from db import get_engine

RAW = Path("data/raw")

# ---------------------------------------------------------------
# 1. CONFIGURACIÓN: qué archivo corresponde a cada tabla,
#    qué columnas son fechas y cuáles son códigos postales
# ---------------------------------------------------------------
TABLAS = {
    "customers": {
        "archivo": "olist_customers_dataset.csv",
        "fechas": [],
        "codigos_postales": ["customer_zip_code_prefix"],
    },
    "orders": {
        "archivo": "olist_orders_dataset.csv",
        "fechas": [
            "order_purchase_timestamp",
            "order_approved_at",
            "order_delivered_carrier_date",
            "order_delivered_customer_date",
            "order_estimated_delivery_date",
        ],
        "codigos_postales": [],
    },
    "order_items": {
        "archivo": "olist_order_items_dataset.csv",
        "fechas": ["shipping_limit_date"],
        "codigos_postales": [],
    },
    "order_payments": {
        "archivo": "olist_order_payments_dataset.csv",
        "fechas": [],
        "codigos_postales": [],
    },
    "order_reviews": {
        "archivo": "olist_order_reviews_dataset.csv",
        "fechas": ["review_creation_date", "review_answer_timestamp"],
        "codigos_postales": [],
    },
    "products": {
        "archivo": "olist_products_dataset.csv",
        "fechas": [],
        "codigos_postales": [],
    },
    "sellers": {
        "archivo": "olist_sellers_dataset.csv",
        "fechas": [],
        "codigos_postales": ["seller_zip_code_prefix"],
    },
    "category_translation": {
        "archivo": "product_category_name_translation.csv",
        "fechas": [],
        "codigos_postales": [],
    },
}

# Columnas que identifican cada fila de forma única (clave primaria)
CLAVES_PRIMARIAS = {
    "orders": "order_id",
    "customers": "customer_id",
    "products": "product_id",
    "sellers": "seller_id",
}

# Columnas que se usan para unir tablas: les creamos un índice
# para que las consultas SQL sean rápidas
INDICES = [
    ("orders", "customer_id"),
    ("order_items", "order_id"),
    ("order_items", "product_id"),
    ("order_items", "seller_id"),
    ("order_payments", "order_id"),
    ("order_reviews", "order_id"),
    ("customers", "customer_unique_id"),
]


# ---------------------------------------------------------------
# 2. FUNCIONES
# ---------------------------------------------------------------
def leer_csv(config):
    """Lee un CSV con los tipos de dato correctos."""
    # Los códigos postales se leen como texto para no perder el 0 inicial
    df = pd.read_csv(
        RAW / config["archivo"],
        dtype={col: str for col in config["codigos_postales"]},
        parse_dates=config["fechas"],
    )
    # Completa con ceros a la izquierda hasta 5 dígitos (1037 -> 01037)
    for col in config["codigos_postales"]:
        df[col] = df[col].str.zfill(5)
    return df


def tipos_mysql(df):
    """Elige el tipo de columna en MySQL para cada columna de texto."""
    tipos = {}
    for col in df.columns:
        # Detecta columnas de texto tanto en pandas 2 ("object") como en pandas 3 ("str")
        if is_object_dtype(df[col]) or is_string_dtype(df[col]):
            largo_maximo = df[col].dropna().astype(str).str.len().max()
            # Textos cortos (ids, estados, ciudades) -> VARCHAR, que se puede indexar
            # Textos largos (comentarios de reseñas) -> TEXT
            tipos[col] = types.VARCHAR(50) if largo_maximo <= 50 else types.TEXT()
    return tipos


# ---------------------------------------------------------------
# 3. PROGRAMA PRINCIPAL
# ---------------------------------------------------------------
def main():
    inicio = time.time()
    engine = get_engine()

    # 3.1 Cargar cada CSV como tabla en MySQL
    for nombre, config in TABLAS.items():
        df = leer_csv(config)
        df.to_sql(
            nombre,
            engine,
            if_exists="replace",  # si la tabla ya existe, la reemplaza
            index=False,          # no subir el índice de pandas
            dtype=tipos_mysql(df),
            chunksize=5000,       # sube de a 5.000 filas
        )
        print(f"✅ {nombre}: {len(df):,} filas cargadas")

    # 3.2 Crear claves primarias e índices
    with engine.begin() as conn:
        for tabla, columna in CLAVES_PRIMARIAS.items():
            conn.execute(text(f"ALTER TABLE {tabla} ADD PRIMARY KEY ({columna})"))
        for tabla, columna in INDICES:
            conn.execute(text(f"CREATE INDEX idx_{tabla}_{columna} ON {tabla} ({columna})"))
    print("✅ Claves primarias e índices creados")

    # 3.3 Verificar: contar filas de cada tabla en MySQL
    print("\nFilas en MySQL:")
    with engine.connect() as conn:
        for nombre in TABLAS:
            filas = conn.execute(text(f"SELECT COUNT(*) FROM {nombre}")).scalar()
            print(f"  {nombre:<22}{filas:>10,}")

    print(f"\nTiempo total: {time.time() - inicio:.0f} segundos")


if __name__ == "__main__":
    main()