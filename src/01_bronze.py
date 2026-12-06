from pathlib import Path
from spark_session import get_spark

spark = get_spark()

(spark.read
    .option("header", True)
    .option("inferSchema", False)
    .csv("data/raw/smart_logistics_dataset.csv")
    .createOrReplaceTempView("raw_csv"))

spark.sql(Path("sql/bronze.sql").read_text())

print("Bronze done.")