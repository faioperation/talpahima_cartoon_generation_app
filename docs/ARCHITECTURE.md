# Architecture & System Design

This document details the software architecture, service topologies, and dependency graphs for the Cartoon Avatar application.

## System Architecture

The project is structured as a multi-tier, microservices-adjacent architecture. Static assets are served via a high-performance reverse proxy, while CPU/GPU-intensive head segmentation runs on a dedicated Python FastAPI worker.

```mermaid
graph TD
    %% Clients
    FlutterClient[Flutter Mobile/Web Client]
    
    %% Gateway / Proxy
    subgraph Gateway [Gateway Layer]
        Nginx[Nginx Reverse Proxy: Port 8029/80]
    end

    %% Internal Services
    subgraph Services [Application Tier]
        ExpressBackend[Express.js Server: Port 3000]
        PythonAIServer[FastAPI AI Server: Port 8000]
    end

    %% Storage & Database
    subgraph DatabaseTier [Storage Tier]
        MongoDB[(MongoDB: Port 27017)]
        DiskStorage[(Shared Docker Volume: uploads/)]
    end

    %% External Networks
    subgraph ExternalServices [External Services]
        ReplicateAPI[Replicate Cloud API]
        HuggingFace[Hugging Face Hub]
    end

    %% Connections
    FlutterClient -->|1. REST Request / Uploads| Nginx
    
    %% Nginx Routing
    Nginx -->|Proxy /api/| ExpressBackend
    Nginx -->|Direct Read /uploads/| DiskStorage

    %% Backend Workflows
    ExpressBackend -->|Query / Save| MongoDB
    ExpressBackend -->|Save Files| DiskStorage
    ExpressBackend -->|2. Get Cartoon| ReplicateAPI
    ExpressBackend -->|3. Get Face-Cut /segment-head| PythonAIServer
    
    %% AI Workflows
    PythonAIServer -->|Download Weights| HuggingFace
    PythonAIServer -->|Read Source Image| ExpressBackend
    PythonAIServer -->|Segment & Process| PythonAIServer
```

## Detailed Service Descriptions

### 1. Reverse Proxy (Nginx)
* **Role**: Single entrypoint for incoming HTTP requests.
* **Responsibilities**:
  * Offloads static file serving for `uploads/` directly from the disk volume to bypass Node.js overhead.
  * Proxies API traffic to the Node.js backend.
  * Manages request timeouts and max request body sizes.

### 2. Node.js Express Backend
* **Role**: Primary business logic, database coordinator, and state controller.
* **Responsibilities**:
  * Validates client device IDs.
  * Manages upload tracking database records.
  * Orchestrates external calls to the Replicate cloud environment.
  * Proxies head-segmentation requests to the local Python AI container.
  * Prunes temporary files once workflows are completed.

### 3. Python FastAPI AI Service
* **Role**: Local deep learning worker.
* **Responsibilities**:
  * Loads the `okaris/head-segmentation` model pipeline.
  * Performs MediaPipe-based face box detection.
  * Cuts and crops heads/faces with clean edge smoothing and side padding.

### 4. Database (MongoDB)
* **Role**: Permanent operational datastore.
* **Collections**:
  * `devices`: Track active device metadata.
  * `originals`: Track permanent original photo uploads.
  * `regeneratedcartoons`: Track transient cartoonified images.
  * `downloadedfaces`: Track final, cropped avatar assets.
