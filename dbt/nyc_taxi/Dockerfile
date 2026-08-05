FROM ghcr.io/astral-sh/uv:python3.11-bookworm-slim

WORKDIR /dbt

RUN uv pip install --system dbt-postgres

COPY dbt/nyc_taxi/ .
COPY dbt/nyc_taxi/profiles.yml /root/.dbt/profiles.yml

ENTRYPOINT ["dbt"]