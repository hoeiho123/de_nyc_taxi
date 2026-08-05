FROM ghcr.io/astral-sh/uv:python3.11-bookworm-slim

WORKDIR /app

RUN uv pip install --system \
    pandas \
    sqlalchemy \
    psycopg2-binary

COPY ingest.py .

ENTRYPOINT ["python", "ingest.py"]