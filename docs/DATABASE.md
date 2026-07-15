# Database Documentation & Design

This project uses **MongoDB** as its primary operational datastore and **Mongoose** as the Object-Document Mapper (ODM).

---

## Entity-Relationship Diagram (Logical)

```
  +--------------+          +-------------------+          +------------------------+
  |    Device    |          |     Original      |          |   RegeneratedCartoon   |
  +--------------+          +-------------------+          +------------------------+
  | deviceId (PK)| 1 ----*  | _id (PK)          | 1 ----*  | _id (PK)               |
  | createdAt    |          | deviceId (FK)     |          | deviceId (FK)          |
  | lastActiveAt |          | filename          |          | originalId (FK)        |
  +--------------+          | filePath          |          | filename               |
                            | imageUrl          |          | filePath               |
                            | fileSize          |          | imageUrl               |
                            | mimeType          |          | fileSize               |
                            | createdAt         |          | mimeType               |
                            +-------------------+          | createdAt              |
                                      |                    +------------------------+
                                      | 1
                                      |
                                      v 1
                            +-------------------+
                            |  DownloadedFace   |
                            +-------------------+
                            | _id (PK)          |
                            | deviceId (FK)     |
                            | originalId (FK)   |
                            | filename          |
                            | filePath          |
                            | faceUrl           |
                            | fileSize          |
                            | mimeType          |
                            | sourceCartoon(FK) |
                            | createdAt         |
                            +-------------------+
```

---

## Schema Definitions

### 1. Device Collection (`devices`)
Tracks registered client instances and session activity.

| Field | Type | Indexes | Validations | Default / Description |
| :--- | :--- | :--- | :--- | :--- |
| `deviceId` | String | Unique, Indexed | Required | Unique ID provided by the client header |
| `createdAt` | Date | None | None | `Date.now` |
| `lastActiveAt`| Date | None | None | `Date.now`, updated on every API query |

### 2. Original Collection (`originals`)
Stores details about the permanently preserved original photos uploaded by users.

| Field | Type | Indexes | Validations | Default / Description |
| :--- | :--- | :--- | :--- | :--- |
| `deviceId` | String | Indexed | Required | Device owner ID |
| `filename` | String | Unique, Indexed | Required | Unique name generated on storage |
| `filePath` | String | None | Begins with `/uploads/originals/` | Checked via pre-validate hook |
| `imageUrl` | String | None | Required | URL pointing to Nginx / Express |
| `fileSize` | Number | None | Min: 0, Max: 10MB | Size in bytes |
| `mimeType` | String | None | ['image/jpeg', 'image/png', 'image/jpg', 'image/webp'] | Mime verification |
| `createdAt` | Date | Indexed | None | `Date.now` |

### 3. Regenerated Cartoon Collection (`regeneratedcartoons`)
Tracks transient files created during cartoonification requests.

| Field | Type | Indexes | Validations | Default / Description |
| :--- | :--- | :--- | :--- | :--- |
| `deviceId` | String | Compound Index | Required | Device owner ID |
| `originalId` | ObjectId | Compound Index | Ref: 'Original', Required | Reference to parent upload |
| `filename` | String | None | Required | Unique temporary filename |
| `filePath` | String | None | Begins with `/uploads/temp/` | Checked via pre-validate hook |
| `imageUrl` | String | None | Required | URL pointing to Nginx / Express |
| `fileSize` | Number | None | Min: 0, Max: 10MB | Size in bytes |
| `mimeType` | String | None | ['image/jpeg', 'image/png', 'image/jpg', 'image/webp'] | Mime verification |
| `createdAt` | Date | Compound Index | None | `Date.now` |

**Compound Indexes:**
* `{ originalId: 1, createdAt: -1 }` - Fast sorting of histories per original image.
* `{ deviceId: 1, createdAt: -1 }` - Fast sorting of all device-owned cartoons.

### 4. Downloaded Face Collection (`downloadedfaces`)
Stores details about permanently processed head segmentation face-cut avatars.

| Field | Type | Indexes | Validations | Default / Description |
| :--- | :--- | :--- | :--- | :--- |
| `deviceId` | String | Compound Index | Required | Device owner ID |
| `originalId` | ObjectId | Unique Index | Ref: 'Original', Required | One face-cut limit per original |
| `filename` | String | Unique Index | Required | Unique permanent filename |
| `filePath` | String | None | Begins with `/uploads/downloaded/` | Checked via pre-validate hook |
| `faceUrl` | String | None | Required | URL pointing to Nginx / Express |
| `fileSize` | Number | None | Min: 0, Max: 10MB | Size in bytes |
| `mimeType` | String | None | ['image/jpeg', 'image/png', 'image/jpg', 'image/webp'] | Mime verification |
| `sourceCartoonId`| ObjectId | None | Ref: 'RegeneratedCartoon', Optional | Used for history tracing |
| `createdAt` | Date | Compound Index | None | `Date.now` |

---

## Database Configuration & Setup

### Local Run / Dev
Database connection string: `mongodb://localhost:27017/cartoon-avatar`

### Docker Compose Run
Connection string: `mongodb://admin:admin_password@mongodb:27017/cartoon-avatar?authSource=admin`

MongoDB uses a persistent docker volume named `toon_mongodb_data` to ensure files survive container restarts.
All schemas use standard Mongo auto-created indexes. On startup, Mongoose automatically invokes `ensureIndexes()` to build any missing indexes.
