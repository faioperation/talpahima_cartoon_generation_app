# Project Audit Report

A comprehensive audit of the Cartoon Avatar Generation codebase has been conducted. Below is the breakdown of findings categorized by severity, along with recommended remediation steps.

---

## 🚨 Critical Severity Issues

### 1. Env Variable Mismatch (Backend)
* **File affected**: [downloadController.js](file:///d:/FAI_Projects/project_14_cartoon_generation_app/backend/controllers/downloadController.js#L59) and [backend/README.md](file:///d:/FAI_Projects/project_14_cartoon_generation_app/backend/README.md#L36)
* **Description**: The database/API interaction code uses `process.env.AI_FACE_SEGMENT_URL` to connect to the head segmentation server. However, the `README.md` instructions specify configuring `AI_SERVER_URL`. Deploying according to the README will result in complete failure when the user attempts to download/crop their cartoon.
* **Remediation**: Align the naming. Standardize all files to use `AI_FACE_SEGMENT_URL` and update the documentation accordingly.

### 2. Hardcoded API Endpoint in Frontend App
* **File affected**: [api_constants.dart](file:///d:/FAI_Projects/project_14_cartoon_generation_app/app-codebase/lib/app/constant/api_constants.dart#L2)
* **Description**: The Flutter application hardcodes `static const String baseUrl = "http://172.252.13.97:8029";`. Hardcoding IP addresses in production apps blocks updates to different servers, makes dynamic environment testing impossible, and breaks domain binding.
* **Remediation**: Implement a configuration pipeline or use Flutter compiler arguments (e.g., `--dart-define=BASE_URL=https://api.yourdomain.com`) to inject the base URL during build.

---

## ⚠️ High Severity Issues

### 1. Lack of Request Authentication
* **File affected**: [deviceValidator.js](file:///d:/FAI_Projects/project_14_cartoon_generation_app/backend/middleware/deviceValidator.js)
* **Description**: The backend uses a validator that only checks if the `x-device-id` header is present. There is no cryptographic signing, session verification, or API key validation. Anyone can send mock requests with arbitrary `x-device-id` values to fetch or modify data.
* **Remediation**: Implement device token pairing/register flow or JWT signature validation to prevent header spoofing.

### 2. Unrestricted AI API Resource Consumption
* **File affected**: [uploadController.js](file:///d:/FAI_Projects/project_14_cartoon_generation_app/backend/controllers/uploadController.js), [regenerateController.js](file:///d:/FAI_Projects/project_14_cartoon_generation_app/backend/controllers/regenerateController.js)
* **Description**: Creating and regenerating cartoons consumes Replicate API tokens, which incur direct per-run financial costs. Because there is no rate limiting or quota tracking per `deviceId`, a single user or bot can trigger hundreds of requests, exhausting API budgets.
* **Remediation**: Implement rate limiting middleware (e.g. `express-rate-limit`) on `/api/upload` and `/api/regenerate` routes.

---

## ⚡ Medium Severity Issues

### 1. Unbounded Storage Accumulation
* **Folder affected**: `uploads/originals` and `uploads/downloaded`
* **Description**: While temporary cartoon versions (`uploads/temp`) are deleted upon downloading, the original photos and final downloaded face-cuts are stored permanently on the local filesystem. Over time, this will exhaust server disk space and lead to service downtime.
* **Remediation**: Set up a background cron job (using node-cron or systemd timers) to archive or delete files older than 30 days, or integrate cloud object storage (AWS S3, GCP Cloud Storage) with lifecycle expiration policies.

### 2. Missing Input Body/Parameter Validation
* **File affected**: [uploadController.js](file:///d:/FAI_Projects/project_14_cartoon_generation_app/backend/controllers/uploadController.js), [downloadController.js](file:///d:/FAI_Projects/project_14_cartoon_generation_app/backend/controllers/downloadController.js)
* **Description**: Except for checking mongoose ObjectId formats, the controllers do not validate fields like request payloads or multipart structures before passing them to secondary handlers.
* **Remediation**: Implement validation middleware using schema validators like Joi or Zod.

---

## ℹ️ Low Severity Issues

### 1. FastApi Trailing Slash POST Behavior
* **File affected**: [ai/main.py](file:///d:/FAI_Projects/project_14_cartoon_generation_app/ai/main.py#L243) and [downloadController.js](file:///d:/FAI_Projects/project_14_cartoon_generation_app/backend/controllers/downloadController.js#L68)
* **Description**: The Python server defines the endpoint `@app.post("/segment-head/")` (with trailing slash), but the backend posts to `/segment-head`. Although modern frameworks might resolve this redirect, POST redirects can sometimes drop payloads or cause redundant roundtrips.
* **Remediation**: Make both endpoint definition and caller path identical (e.g., `/api/segment-head` without trailing slashes).
