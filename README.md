# 🎭 Cartoon Avatar Generation Platform

Welcome to the enterprise-level repository for the **Cartoon Avatar Generation Platform**. This system allows users to upload photos, stylize them into cartoon form using generative models, and perform automated face-detection & head-segmentation to produce premium transparent avatars.

---

## 🏗️ Architecture & Component Design

The platform consists of three main sub-systems:

1. **Frontend App (`/app-codebase`)**: Built with **Flutter**, containing modern UI flows for camera capture, image uploads, variant regeneration history, and crop previews.
2. **Express Backend Server (`/backend`)**: Handles device registrations, media storage states, Replicate cloud requests, and proxy calls.
3. **Python FastAPI Segmenter (`/ai`)**: A dedicated PyTorch service running a U-Net model with a ResNet encoder for precise head segmentation and transparency mapping.

### System Flow
```mermaid
graph TD
    FlutterClient[Flutter App] -->|Proxy API / uploads| Nginx[Nginx Proxy]
    Nginx -->|Route API| Express[Express Backend]
    Nginx -->|Serve Static| Storage[(Shared Storage Volume)]
    Express -->|Run Style Transfer| Replicate[Replicate API]
    Express -->|Run Head Segment| AI[FastAPI Segmenter]
    Express -->|Save Records| Mongo[(MongoDB)]
```

For more in-depth architectural graphs, visit the [Architecture Documentation](file:///d:/FAI_Projects/project_14_cartoon_generation_app/docs/ARCHITECTURE.md).

---

## 🛠️ Technology Stack

* **Client**: Flutter (Dart) 3.9+ (utilizing Dio, GoRouter, ML Kit Face Detection)
* **Backend Gateway**: Nginx
* **Backend API**: Node.js, Express, Mongoose
* **AI Processing**: Python 3.10, FastAPI, PyTorch CPU, MediaPipe, OpenCV
* **Datastore**: MongoDB 6.0

---

## 🚀 Getting Started

### Prerequisites
* Docker and Docker Compose installed.
* A valid Replicate API token (required for styling).

### Running Locally (Quick Start)
1. Clone the repository and copy the environment template:
   ```bash
   cp .env.example .env
   ```
2. Edit `.env` to include your `REPLICATE_API_TOKEN`.
3. Spin up the entire microservices stack in development mode:
   ```bash
   docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
   ```

The APIs will be exposed via Nginx at `http://localhost:8029`.

For step-by-step setup walkthroughs (including bare-metal running options), see the [Development Setup Guide](file:///d:/FAI_Projects/project_14_cartoon_generation_app/docs/DEVELOPMENT_GUIDE.md).

---

## 📂 Documentation Manifest

Detailed specification guides are available in the `docs/` folder:

* 📄 **[Project Audit Report](file:///d:/FAI_Projects/project_14_cartoon_generation_app/docs/PROJECT_AUDIT.md)**: Details bugs, vulnerabilities, and bottlenecks found.
* 📄 **[API Specification](file:///d:/FAI_Projects/project_14_cartoon_generation_app/docs/API_DOCUMENTATION.md)**: Full REST endpoints list with requests and responses.
* 📄 **[Database Design](file:///d:/FAI_Projects/project_14_cartoon_generation_app/docs/DATABASE.md)**: Mongo Collections schemas and indexes.
* 📄 **[AI Pipelines](file:///d:/FAI_Projects/project_14_cartoon_generation_app/docs/AI_DOCUMENTATION.md)**: Detailed explanations of crop boxes, models, and blur filters.
* 📄 **[Production Deployment Guide](file:///d:/FAI_Projects/project_14_cartoon_generation_app/docs/DEPLOYMENT_GUIDE.md)**: Guides on VPS hosting, Nginx reverse proxying, and SSL configuration.
