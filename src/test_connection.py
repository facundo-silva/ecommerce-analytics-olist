import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL   # arma la dirección de forma segura

# 1. Leer los datos de conexión del archivo .env
load_dotenv()

# 2. Armar la dirección pasando cada dato por separado
#    (así funcionan contraseñas con símbolos como @, # o :)
url = URL.create(
    drivername="mysql+pymysql",
    username=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    host=os.getenv("DB_HOST"),
    port=int(os.getenv("DB_PORT")),
    database=os.getenv("DB_NAME"),
)

# 3. Conectarse y hacer una consulta simple
engine = create_engine(url)
with engine.connect() as conn:
    version = conn.execute(text("SELECT VERSION();")).scalar()
    print("Conexión a MySQL OK ✅  - versión:", version)

# 4. Revisar que estén los CSV
archivos = [a for a in os.listdir("data/raw") if a.endswith(".csv")]
print(f"\nCSV encontrados: {len(archivos)}")
for a in archivos:
    print("  -", a)