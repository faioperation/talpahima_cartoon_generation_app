# API Specification

All routes require the client to specify a unique device identifier in the headers.

---

## Global Headers

| Header | Type | Description | Required | Example |
| :--- | :--- | :--- | :--- | :--- |
| `x-device-id` | String | Unique Device UUID | Yes | `f47ac10b-58cc-4372-a567-0e02b2c3d479` |
| `Content-Type` | String | Request format | Yes (for uploads) | `application/json` or `multipart/form-data` |

---

## Endpoints

### 1. Upload Original Image & Generate Cartoon
* **Method**: `POST`
* **Route**: `/api/upload`
* **Content-Type**: `multipart/form-data`
* **Request Body**:
  * `image`: Binary image file (JPEG, PNG, WebP) - Max 10MB
* **Success Response (201 Created)**:
```json
{
  "success": true,
  "data": {
    "original": {
      "id": "603d2e9b8971f11cbcc8ffaa",
      "imageUrl": "http://localhost:8029/uploads/originals/1736123456789_f47ac10b.jpg",
      "fileSize": 2456789,
      "createdAt": "2026-07-15T04:00:00.000Z"
    },
    "cartoon": {
      "id": "603d2e9b8971f11cbcc8ffab",
      "imageUrl": "http://localhost:8029/uploads/temp/1736123456790_603d2e9b8971f11cbcc8ffaa.jpg",
      "createdAt": "2026-07-15T04:00:02.000Z"
    }
  }
}
```

---

### 2. Regenerate Cartoon
* **Method**: `POST`
* **Route**: `/api/regenerate/:originalId`
* **URL Params**:
  * `originalId`: The Mongo ID of the original uploaded image
* **Success Response (201 Created)**:
```json
{
  "success": true,
  "data": {
    "original": {
      "id": "603d2e9b8971f11cbcc8ffaa",
      "imageUrl": "http://localhost:8029/uploads/originals/1736123456789_f47ac10b.jpg",
      "fileSize": 2456789,
      "createdAt": "2026-07-15T04:00:00.000Z"
    },
    "cartoons": [
      {
        "id": "603d2e9b8971f11cbcc8ffac",
        "imageUrl": "http://localhost:8029/uploads/temp/1736123456890_603d2e9b8971f11cbcc8ffaa.jpg",
        "fileSize": 1892345,
        "createdAt": "2026-07-15T04:05:00.000Z"
      },
      {
        "id": "603d2e9b8971f11cbcc8ffab",
        "imageUrl": "http://localhost:8029/uploads/temp/1736123456790_603d2e9b8971f11cbcc8ffaa.jpg",
        "fileSize": 1923456,
        "createdAt": "2026-07-15T04:00:02.000Z"
      }
    ],
    "count": 2
  }
}
```

---

### 3. Download & Cut Face from Cartoon
* **Method**: `POST`
* **Route**: `/api/download/:cartoonId`
* **URL Params**:
  * `cartoonId`: The Mongo ID of the chosen regenerated cartoon version
* **Description**: Triggers the face-cut segmentation pipeline. Saves the final avatar permanently. Deletes all temporary generated cartoons under `/uploads/temp/` and database mappings for that original image to save space.
* **Success Response (201 Created)**:
```json
{
  "success": true,
  "data": {
    "downloadedFace": {
      "id": "603d2e9b8971f11cbcc8ffad",
      "faceUrl": "http://localhost:8029/uploads/downloaded/1736123456900_603d2e9b8971f11cbcc8ffaa.jpg",
      "originalId": "603d2e9b8971f11cbcc8ffaa",
      "fileSize": 567890,
      "createdAt": "2026-07-15T04:10:00.000Z"
    }
  }
}
```

---

### 4. Fetch All Uploaded Originals
* **Method**: `GET`
* **Route**: `/api/originals`
* **Success Response (200 OK)**:
```json
{
  "success": true,
  "data": {
    "originals": [
      {
        "id": "603d2e9b8971f11cbcc8ffaa",
        "imageUrl": "http://localhost:8029/uploads/originals/1736123456789_f47ac10b.jpg",
        "fileSize": 2456789,
        "createdAt": "2026-07-15T04:00:00.000Z"
      }
    ],
    "count": 1
  }
}
```

---

### 5. Fetch Final Downloaded Face-Cuts (History)
* **Method**: `GET`
* **Route**: `/api/downloaded-faces`
* **Query Params**:
  * `page`: Page index (default: 1)
  * `limit`: Page count (default: 50)
* **Success Response (200 OK)**:
```json
{
  "success": true,
  "data": {
    "downloadedFaces": [
      {
        "id": "603d2e9b8971f11cbcc8ffad",
        "faceUrl": "http://localhost:8029/uploads/downloaded/1736123456900_603d2e9b8971f11cbcc8ffaa.jpg",
        "fileSize": 567890,
        "original": {
          "id": "603d2e9b8971f11cbcc8ffaa",
          "imageUrl": "http://localhost:8029/uploads/originals/1736123456789_f47ac10b.jpg",
          "createdAt": "2026-07-15T04:00:00.000Z"
        },
        "createdAt": "2026-07-15T04:10:00.000Z"
      }
    ]
  }
}
```

---

### 6. Health Check
* **Method**: `GET`
* **Route**: `/health`
* **Success Response (200 OK)**:
```json
{
  "status": "ok",
  "message": "Server is online"
}
```
