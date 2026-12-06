FROM python:3.12-slim
WORKDIR /app
RUN pip install --no-cache-dir 'streamlit>=1.51,<2' 'psycopg[binary]>=3.2,<4'
COPY app.py templates.py .
CMD ["streamlit", "run", "app.py", "--server.address=0.0.0.0", "--server.headless=true", "--browser.gatherUsageStats=false"]
