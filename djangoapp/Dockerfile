
# ==========================================
# 1. BUILDER STAGE
# ==========================================
FROM python:3.12-slim AS django-builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential libpq-dev \
    && rm -rf /var/lib/apt/lists/*

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt .

RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt


# ==========================================
# 2. TEST STAGE
# ==========================================
FROM django-builder AS django-test

WORKDIR /app

COPY manage.py .
COPY djangoapp/ ./djangoapp
COPY messages_app/ ./messages_app
COPY requirements.txt .

ENV SECRET_KEY=ci-test-secret \
    DEBUG=False \
    DB_HOST=postgres \
    DB_NAME=ci_test_db \
    DB_USER=ci_user \
    DB_PASSWORD=ci_password \
    DB_PORT=5432 \
    DB_SSLMODE=disable

RUN python manage.py collectstatic --no-input

CMD ["python", "manage.py", "test"]


# ==========================================
# 3. PRODUCTION RUNTIME STAGE
# ==========================================
FROM python:3.12-slim AS django-runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=django-builder /opt/venv /opt/venv

COPY manage.py .
COPY djangoapp/ ./djangoapp
COPY messages_app/ ./messages_app
COPY requirements.txt .


RUN adduser --disabled-password --gecos "" appuser && \
    chown -R appuser:appuser /app

USER appuser

RUN python manage.py collectstatic --no-input

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health/', timeout=3).read()"]

CMD ["gunicorn", "djangoapp.wsgi:application","--bind", "0.0.0.0:8000","--workers", "2","--timeout", "30","--graceful-timeout", "30"]
