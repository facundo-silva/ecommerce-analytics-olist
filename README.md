# 📦 Analítica de E-commerce: Pagos, Logística y Clientes

Análisis de punta a punta de **~100.000 pedidos reales** del marketplace brasileño Olist (2016-2018): ingesta con Python, validación de calidad de datos, modelado y análisis en MySQL, y un dashboard en Power BI.

**Pregunta central:** ¿cómo pagan los clientes, se cumplen los plazos de entrega y cómo afecta la logística a la satisfacción y la recompra?

---

## 🔑 Hallazgos principales

1. **Los problemas de transporte explican el 87% de los atrasos.** En las entregas tardías, el transporte pasa de 8 a 28 días; el despacho del vendedor, solo de 3 a 6.
2. **Un atraso cuadruplica las reseñas negativas:** de 12,4% (entrega a tiempo) a 49,4% (1 a 7 días tarde) y ~80% con 8 o más días.
3. **Los clientes con una primera entrega tardía vuelven 27% menos**, en un negocio donde solo el 3% de los clientes recompra.
4. **Las cuotas triplican el ticket promedio** (de 101 a 334 BRL). Casi todas son sin interés; el recargo aparece en el 0,3% de los pedidos y llega al 17% en 11 o más cuotas.
5. **Plazos inflados:** Olist promete 24 días y entrega en 12,5. Protege la satisfacción, pero podría estar frenando ventas.

**Recomendación:** priorizar la mejora de transportistas en Río de Janeiro (12% de atrasos sobre 12.350 pedidos) y en el Nordeste (hasta 21%).

📄 Detalle completo: [docs/hallazgos.md](docs/hallazgos.md)

---

## 📊 Dashboard

![Ventas y Pagos](dashboard/img/01_ventas_pagos.png)
![Logística](dashboard/img/02_logistica.png)
![Satisfacción y Clientes](dashboard/img/03_satisfaccion_clientes.png)

---

## 🏗️ Arquitectura

```
CSV (Kaggle) ──► Python ──► MySQL ──► Vistas SQL ──► Power BI
                 load_data.py   tablas    stg_* (limpieza)
                 quality_checks.py        fact_orders (1 fila por pedido)
```

- **Ingesta (Python):** carga 8 tablas con tipos correctos (fechas, códigos postales como texto), claves primarias e índices. Un solo comando, reproducible.
- **Calidad de datos:** 13 chequeos automáticos (consistencia, fechas imposibles, duplicados, integridad entre tablas y conciliación de montos). [Reporte](docs/reporte_calidad.md) · [Decisiones](docs/decisiones_calidad.md)
- **Modelado (SQL):** capa de staging con las decisiones de limpieza y una tabla de hechos con una fila por pedido. Productos y pagos se agregan por separado antes de unirlos, para evitar duplicar montos. Validado con conciliación: el total de ventas coincide al centavo con el origen.
- **Análisis (SQL):** CTEs, window functions (`ROW_NUMBER`, `LAG`, `RANK`), análisis de cohortes y tramos.
- **Visualización (Power BI):** 3 páginas con medidas DAX y títulos orientados a conclusiones.

---

## 🧰 Herramientas

Python (pandas, SQLAlchemy) · MySQL · SQL · Power BI (DAX) · Git/GitHub · VS Code · Jupyter

---

## 📁 Estructura del repositorio

```
├── src/
│   ├── db.py                  # conexión reutilizable a MySQL
│   ├── load_data.py           # ingesta de los CSV
│   └── quality_checks.py      # chequeos de calidad
├── sql/
│   ├── 01_staging.sql         # vistas limpias y fact_orders
│   ├── 02_pagos.sql           # análisis de pagos y ventas
│   ├── 03_logistica.sql       # análisis de logística
│   └── 04_clientes.sql        # recompra, cohortes y satisfacción
├── notebooks/
│   └── 01_exploracion.ipynb   # exploración inicial
├── dashboard/
│   └── olist_dashboard.pbix
└── docs/                      # diccionario, diagrama, calidad y hallazgos
```

---

## ▶️ Cómo reproducirlo

1. Clonar el repositorio y crear un entorno:
   ```bash
   conda create -n olist python=3.12 -y
   conda activate olist
   pip install -r requirements.txt
   ```
2. Crear la base de datos en MySQL: `CREATE DATABASE olist;`
3. Copiar `.env.example` como `.env` y completar los datos de conexión.
4. Descargar el [dataset de Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) y ubicar los CSV en `data/raw/`.
5. Ejecutar:
   ```bash
   python src/load_data.py
   python src/quality_checks.py
   ```
6. Ejecutar los archivos de `sql/` en orden (01 a 04).
7. Abrir `dashboard/olist_dashboard.pbix` y actualizar la conexión a tu MySQL.

---

## 🤖 El proyecto se realizó utilizando el apoyo de IA (Claude)

---

## 👤 Autor

**Facundo Silva** · Montevideo, Uruguay
[GitHub](https://github.com/facundo-silva) · [LinkedIn](TU_LINK_DE_LINKEDIN)