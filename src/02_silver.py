from pathlib import Path
from spark_session import get_spark

PROJECT_ROOT = Path(__file__).resolve().parent.parent

spark = get_spark()
spark.sparkContext.setLogLevel("ERROR")

df = spark.read.format("delta").load(str(PROJECT_ROOT / "data/bronze/bronze_table"))
df.createOrReplaceTempView("bronze_view")

spark.sql((PROJECT_ROOT / "sql/silver.sql").read_text())
print("Silver done.")