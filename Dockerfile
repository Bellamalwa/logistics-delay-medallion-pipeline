# 1. Start with a base image that has Python 3.11 and Java 17 pre-installed
FROM python:3.11-slim

# 2. Installing  Java 17 (Required for Spark)
RUN apt-get update && \
    apt-get install -y openjdk-17-jre-headless && \
    apt-get clean;

# 3. Set Java environment variables
ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
ENV PATH=$JAVA_HOME/bin:$PATH

# 4. Set the working directory inside the container
WORKDIR /app

# 5. Copy requirements first (this caches the install step to make builds faster)
COPY requirements.txt .

# 6. Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# 7. Copy the rest of your project files into the container
COPY . .

# 8. The command to run when the container starts
CMD ["python", "src/01_bronze.py"]