FROM python:3.14-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

RUN groupadd --gid 10001 django \
    && useradd --uid 10001 --gid django \
       --create-home --shell /usr/sbin/nologin django

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY --chown=django:django manage.py .
COPY --chown=django:django app/config/ ./config/

USER django

EXPOSE 8000

CMD ["gunicorn", "config.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "2", "--timeout", "60", "--access-logfile", "-", "--error-logfile", "-"]
