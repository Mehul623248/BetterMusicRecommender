# Stage 1: Build React frontend
FROM node:20-alpine AS frontend-build
WORKDIR /usr/src/app/frontend

COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

# Stage 2: Python backend serving React build + API
FROM python:3.11-slim
WORKDIR /app

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY backend/ ./

# Flask expects frontend build at project_root/frontend/build (project_root = parent of /app)
COPY --from=frontend-build /usr/src/app/frontend/build /frontend/build

EXPOSE 5000
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app:app"]
