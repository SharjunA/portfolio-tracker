FROM python:3.12-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

COPY requirements.txt .

RUN apt-get update && apt-get install -y \
    gcc \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir -r requirements.txt

COPY core/ core/
COPY db/*.py db/
COPY config/settings.py config/
COPY reports/ reports/
COPY scheduler/ scheduler/
COPY utils/ utils/
COPY main.py .

CMD ["python", "main.py"]