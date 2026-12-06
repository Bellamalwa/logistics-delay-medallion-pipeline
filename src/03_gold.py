from pyspark.sql import SparkSession
from delta import configure_spark_with_delta_pip
from pathlib import Path 

# Set up the absolute path
PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Start the Spark session
builder = SparkSession.builder \
    .appName("Logistics_Gold_Layer") \
    .config("spark.sql.extensions", "io.delta.sql.DeltaSparkSessionExtension") \
    .config("spark.sql.catalog.spark_catalog", "org.apache.spark.sql.delta.catalog.DeltaCatalog")

# This line fixes the Java error!
spark = configure_spark_with_delta_pip(builder).getOrCreate()

# 3. Load the Silver table using the EXACT absolute path
silver_path = str(PROJECT_ROOT / "data/02_silver/silver_table")

# Load the Silver table so SQL can see it
spark.read.format("delta").load(silver_path).createOrReplaceTempView("silver_table")

# Read your SQL file
sql_file_path = "sql/03_gold.sql"
with open(sql_file_path, "r") as file:
    sql_query = file.read()

# Split the file by semicolons (because you have multiple CREATE TABLE statements)
queries = sql_query.split(";")

#  Run each query one by one
for query in queries:
    clean_query = query.strip()
    if clean_query: # Skip empty lines
        print(f"Executing: {clean_query[:50]}...") # Print the start of the query
        spark.sql(clean_query)

print("Gold layer successfully created!")