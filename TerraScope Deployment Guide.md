# TerraScope Deployment Guide

This guide provides instructions for deploying the TerraScope backend (Flask) and frontend (React) applications.

## 1. Overview

TerraScope consists of a Flask backend API that provides Air Quality Index (AQI) data and a React frontend that visualizes this data on a map. For production deployment, it is recommended to use a WSGI server like Gunicorn for the Flask application and a web server like Nginx or Apache to serve the static frontend files and act as a reverse proxy for the backend.

## 2. Prerequisites

Before deployment, ensure your server environment has the following installed:

*   **Python 3.8+**
*   **pip** (Python package installer)
*   **Node.js** (LTS version recommended)
*   **npm** (Node Package Manager)
*   **git** (for cloning the repository)
*   **Virtual environment** (e.g., `venv` or `conda`) for Python dependencies

## 3. Backend Deployment (Flask with Gunicorn)

### 3.1. Setup

1.  **Clone the repository:**
    ```bash
    git clone <your-repository-url>
    cd terracope_backend
    ```
    *(Note: Replace `<your-repository-url>` with the actual URL of your repository.)*

2.  **Create and activate a Python virtual environment:**
    ```bash
    python3 -m venv venv
    source venv/bin/activate
    ```

3.  **Install Python dependencies:**
    Use the provided `requirements.txt` file to install all necessary Python packages.
    ```bash
    pip install -r requirements.txt
    ```

### 3.2. Gunicorn Configuration

We will use Gunicorn to serve the Flask application. A `gunicorn_config.py` file has been generated for you.

**`gunicorn_config.py` content:**
```python
import os

bind = "0.0.0.0:5000"
workers = os.cpu_count() * 2 + 1 # Recommended number of workers
worker_class = "sync"
# accesslog = "-" # Log to stdout
# errorlog = "-" # Log to stdout
loglevel = "info"

# Path to the Flask application entry point
# Assuming your create_app() function is in src/main.py
wsgi_app = "src.main:create_app()"
```

### 3.3. Running the Backend

To start the backend server using Gunicorn:

```bash
cd /path/to/your/terracope_backend
source venv/bin/activate
gunicorn -c gunicorn_config.py
```

This will start the Flask application on `http://0.0.0.0:5000`.

## 4. Frontend Deployment (React)

### 4.1. Setup

1.  **Navigate to the frontend directory:**
    ```bash
    cd /path/to/your/terracope_frontend
    ```

2.  **Install Node.js dependencies:**
    ```bash
    npm install --legacy-peer-deps
    ```
    *(Note: `--legacy-peer-deps` is used to resolve potential dependency conflicts.)*

### 4.2. Build for Production

Generate the optimized static files for the frontend application:

```bash
npm run build
```

This command will create a `dist` directory (or similar, depending on your `vite.config.js`) containing the production-ready HTML, CSS, and JavaScript files.

### 4.3. Serving the Frontend

The contents of the `dist` directory should be served by a static file server (e.g., Nginx, Apache, or a cloud storage service like AWS S3/Google Cloud Storage). You can configure your web server to serve these files. For example, with Nginx, you might have a configuration like this:

```nginx
server {
    listen 80;
    server_name your_domain.com;

    location / {
        root /path/to/your/terracope_frontend/dist;
        try_files $uri /index.html;
    }

    location /aqi/ {
        proxy_pass http://127.0.0.1:5000/aqi/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

*(Note: Adjust `/path/to/your/terracope_frontend/dist` and `your_domain.com` accordingly. The `proxy_pass` directive assumes your backend is running on `http://127.0.0.1:5000`.)*

## 5. Environment Variables

For production, ensure that any sensitive information or configuration settings (e.g., API keys, database credentials) are managed using environment variables, not hardcoded in your application. For example, if your backend needs to access NASA Earthdata, ensure the necessary credentials are set as environment variables on your server.

## 6. HTTPS

It is highly recommended to configure HTTPS for your deployed application to secure communication between clients and your server. You can achieve this using tools like Let's Encrypt with Certbot.

## 7. Provided Files

Attached to this report are the following files:

*   `requirements.txt`: Python dependencies for the backend.
*   `gunicorn_config.py`: Gunicorn configuration for the backend.
*   `terrascope_frontend/dist/`: The built frontend application files (HTML, CSS, JS).

With these instructions and files, you should be able to deploy your TerraScope application successfully. If you encounter any issues, please refer to the documentation for Flask, React, Gunicorn, and your chosen web server.

