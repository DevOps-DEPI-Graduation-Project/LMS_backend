FROM python:3.11.9-slim

WORKDIR /app

RUN apt-get update && apt-get install -y \
    default-libmysqlclient-dev \
    build-essential \
    pkg-config \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Whitenoise manifest storage needs collected static files baked into the image.
# Dummy values only satisfy settings.py at build time; real ones come from the cluster.
RUN secret_key=build-only EMAIL_USE_TLS=False python manage.py collectstatic --noinput

EXPOSE 8000

CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "3", "--timeout", "600", "config.wsgi:application"]
