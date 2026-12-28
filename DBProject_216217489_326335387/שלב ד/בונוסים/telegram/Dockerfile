FROM python:3.13-slim
RUN pip install --no-cache-dir "psycopg[binary]==3.3.9"
COPY telegram_sender.py /app/telegram_sender.py
CMD ["python", "-u", "/app/telegram_sender.py"]
