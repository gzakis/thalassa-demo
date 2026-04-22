FROM python:3.11-slim

WORKDIR /app

# Python deps
COPY server/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

# App code + static assets
COPY server/ ./
COPY website/ ./website/
COPY documents/ ./documents/
COPY manual_upload/ ./manual_upload/

# Optionally include cheatsheet if present (glob bracket trick makes COPY
# succeed with 0 files if DEMO_CHEATSHEET.md does not yet exist).
COPY DEMO_CHEATSHEET.m[d] ./

EXPOSE 8000
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
