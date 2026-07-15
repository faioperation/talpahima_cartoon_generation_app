# Development Setup Guide

This guide walks you through setting up and running the Cartoon Avatar generation app workspace locally.

---

## Workspace Layout
The repository is split into three directories:
1. `/backend`: Node.js Express server.
2. `/ai`: Python FastAPI segmentation worker.
3. `/app-codebase`: Flutter client application.

---

## Option 1: Quick Start with Docker (Recommended)

You can spin up the entire backend stack (including MongoDB, Express backend, and the FastAPI segmenter) using a single command:

1. Copy and configure the environment:
```bash
cp .env.example .env
```
Make sure to fill in your `REPLICATE_API_TOKEN` in the `.env` file.

2. Start the dev environment:
```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
```
This mounts the source code inside the containers and runs:
* Express Backend with `node --watch server.js` (hot-reloads on file edits).
* FastAPI Server with `uvicorn main:app --reload` (hot-reloads on file edits).

---

## Option 2: Running Services Locally (Without Docker)

If you prefer to run the services bare-metal on your host:

### 1. MongoDB Database
Ensure MongoDB is installed and running on port 27017.

### 2. Express Backend Server
1. Navigate to `/backend` and install dependencies:
```bash
cd backend
npm install
```
2. Create and fill out `backend/.env`:
```env
PORT=3000
NODE_ENV=development
MONGODB_URI=mongodb://localhost:27017/cartoon-avatar
AI_FACE_SEGMENT_URL=http://localhost:8000
BASE_URL=http://localhost:3000
REPLICATE_API_TOKEN=your_token
```
3. Run the backend:
```bash
npm run dev
```

### 3. Python AI Server
1. Navigate to `/ai`, create a virtual environment, and install dependencies:
```bash
cd ai
python -m venv venv
# On Linux/macOS:
source venv/bin/activate
# On Windows:
venv\Scripts\activate
pip install -r requirements.txt
```
2. Run the FastAPI development server:
```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

---

## Configuring the Flutter Application

1. Open `app-codebase/lib/app/constant/api_constants.dart`.
2. Update the `baseUrl` constant to match your local Express server address:
   * **For iOS Simulator**: Use `http://localhost:8029` (or `http://localhost:3000` if running without Nginx).
   * **For Android Emulator**: Use `http://10.0.2.2:8029` (as `10.0.2.2` maps to the host machine loopback interface).
   * **For physical test devices**: Use the local IP of your development computer (e.g. `http://192.168.1.50:8029`).
