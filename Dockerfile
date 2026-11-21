FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=10000 \
    STATE_DB=/var/data/state.sqlite3

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py sitecustomize.py ./
RUN mkdir -p /var/data

EXPOSE 10000
VOLUME ["/var/data"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=45s --retries=3 \
  CMD python -c "import urllib.request; u=urllib.request.urlopen('http://127.0.0.1:10000/health',timeout=4); assert u.status == 200"

CMD ["python", "app.py"]
