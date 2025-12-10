# RESTful API Endpoint Specifications

## Base URL
`/api/v1`

## Standard Response Format

### Success Response
```json
{
  "success": true,
  "data": {}, // Response data
  "message": "Operation completed successfully",
  "timestamp": "2024-01-01T00:00:00Z"
}
```

### Error Response
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid input data",
    "details": {} // Optional field-specific errors
  },
  "timestamp": "2024-01-01T00:00:00Z"
}
```

## Authentication Endpoints

### POST /auth/register
Register a new user account.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securePassword123",
  "name": "John Doe"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "name": "John Doe",
      "created_at": "2024-01-01T00:00:00Z"
    },
    "token": "jwt_token_here"
  }
}
```

### POST /auth/login
Authenticate user and return JWT token.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securePassword123"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "name": "John Doe"
    },
    "token": "jwt_token_here",
    "expires_at": "2024-01-08T00:00:00Z"
  }
}
```

### POST /auth/logout
Invalidate current session.

**Headers:** `Authorization: Bearer <token>`

**Response:**
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

### POST /auth/refresh
Refresh JWT token.

**Headers:** `Authorization: Bearer <token>`

**Response:**
```json
{
  "success": true,
  "data": {
    "token": "new_jwt_token_here",
    "expires_at": "2024-01-08T00:00:00Z"
  }
}
```

## User Management Endpoints

### GET /users/profile
Get current user profile.

**Headers:** `Authorization: Bearer <token>`

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "name": "John Doe",
    "created_at": "2024-01-01T00:00:00Z",
    "updated_at": "2024-01-01T00:00:00Z"
  }
}
```

### PUT /users/profile
Update user profile.

**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "name": "Jane Doe",
  "email": "jane@example.com"
}
```

### PUT /users/password
Change user password.

**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "current_password": "oldPassword",
  "new_password": "newPassword123"
}
```

## Entity Management Endpoints

### GET /entities
Get entities with optional filtering and pagination.

**Query Parameters:**
- `parent_id` (UUID, optional): Filter by parent entity
- `category_id` (UUID, optional): Filter by category
- `tag_ids` (UUID[], optional): Filter by tags
- `location` (string, optional): Filter by location
- `search` (string, optional): Search in name/description
- `page` (int, default: 1): Page number
- `limit` (int, default: 20): Items per page
- `include_hierarchy` (boolean, default: false): Include children

**Response:**
```json
{
  "success": true,
  "data": {
    "entities": [
      {
        "id": "uuid",
        "name": "Electronics Box",
        "description": "Box for electronic components",
        "quantity": null,
        "location": "Office",
        "parent_id": null,
        "created_by": "uuid",
        "created_at": "2024-01-01T00:00:00Z",
        "updated_at": "2024-01-01T00:00:00Z",
        "categories": [
          {
            "id": "uuid",
            "name": "Storage"
          }
        ],
        "tags": [
          {
            "id": "uuid",
            "name": "fragile",
            "color": "#ff6b6b"
          }
        ],
        "children_count": 5
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 50,
      "total_pages": 3
    }
  }
}
```

### GET /entities/{id}
Get specific entity by ID.

**Path Parameters:**
- `id` (UUID): Entity ID

**Query Parameters:**
- `include_hierarchy` (boolean, default: false): Include full hierarchy
- `include_path` (boolean, default: false): Include path from root

### POST /entities
Create new entity.

**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "name": "New Item",
  "description": "Item description",
  "quantity": 5,
  "location": "Office",
  "parent_id": "uuid", // optional
  "category_ids": ["uuid1", "uuid2"], // optional
  "tag_ids": ["uuid1", "uuid2"] // optional
}
```

### PUT /entities/{id}
Update existing entity.

**Headers:** `Authorization: Bearer <token>`

**Request Body:** Same as create, all fields optional.

### DELETE /entities/{id}
Delete entity and all its children.

**Headers:** `Authorization: Bearer <token>`

**Query Parameters:**
- `confirm` (boolean, required): Must be true for deletion

### GET /entities/{id}/hierarchy
Get full hierarchy starting from entity.

**Response:**
```json
{
  "success": true,
  "data": {
    "entity": {
      "id": "uuid",
      "name": "Root Entity",
      "level": 0
    },
    "children": [
      {
        "id": "uuid",
        "name": "Child Entity",
        "level": 1,
        "children": [...]
      }
    ]
  }
}
```

### GET /entities/{id}/path
Get path from root to specific entity.

**Response:**
```json
{
  "success": true,
  "data": {
    "path": [
      {
        "id": "uuid",
        "name": "Root Entity",
        "level": 0
      },
      {
        "id": "uuid",
        "name": "Parent Entity",
        "level": 1
      },
      {
        "id": "uuid",
        "name": "Target Entity",
        "level": 2
      }
    ]
  }
}
```

### POST /entities/{id}/move
Move entity to new parent.

**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "new_parent_id": "uuid" // null for root level
}
```

## Category Management Endpoints

### GET /categories
Get all categories.

**Response:**
```json
{
  "success": true,
  "data": {
    "categories": [
      {
        "id": "uuid",
        "name": "Electronics",
        "description": "Electronic devices",
        "entity_count": 15,
        "created_at": "2024-01-01T00:00:00Z"
      }
    ]
  }
}
```

### POST /categories
Create new category.

**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "name": "New Category",
  "description": "Category description"
}
```

### PUT /categories/{id}
Update category.

### DELETE /categories/{id}
Delete category (if not in use).

## Tag Management Endpoints

### GET /tags
Get all tags.

**Response:**
```json
{
  "success": true,
  "data": {
    "tags": [
      {
        "id": "uuid",
        "name": "fragile",
        "color": "#ff6b6b",
        "entity_count": 8,
        "created_at": "2024-01-01T00:00:00Z"
      }
    ]
  }
}
```

### POST /tags
Create new tag.

**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "name": "new_tag",
  "color": "#4ecdc4"
}
```

## Reporting Endpoints

### GET /reports/summary
Get inventory summary.

**Headers:** `Authorization: Bearer <token>`

**Query Parameters:**
- `group_by` (string): "category", "location", or "none"

**Response:**
```json
{
  "success": true,
  "data": {
    "total_entities": 150,
    "total_quantity": 500,
    "categories": [
      {
        "name": "Electronics",
        "entity_count": 45,
        "total_quantity": 120
      }
    ],
    "locations": [
      {
        "name": "Office",
        "entity_count": 80,
        "total_quantity": 300
      }
    ]
  }
}
```

### GET /reports/export
Export inventory data.

**Headers:** `Authorization: Bearer <token>`

**Query Parameters:**
- `format` (string): "csv" or "json"
- `filters` (object): Same filters as /entities

**Response:** File download with appropriate Content-Type.

## Audit Log Endpoints

### GET /audit-logs
Get audit logs with filtering.

**Headers:** `Authorization: Bearer <token>`

**Query Parameters:**
- `user_id` (UUID, optional): Filter by user
- `entity_id` (UUID, optional): Filter by entity
- `action` (string, optional): Filter by action
- `start_date` (date, optional): Start date filter
- `end_date` (date, optional): End date filter
- `page` (int, default: 1)
- `limit` (int, default: 50)

**Response:**
```json
{
  "success": true,
  "data": {
    "logs": [
      {
        "id": "uuid",
        "user_id": "uuid",
        "user_name": "John Doe",
        "entity_id": "uuid",
        "entity_name": "Electronics Box",
        "action": "CREATE",
        "old_values": null,
        "new_values": {
          "name": "Electronics Box",
          "quantity": null
        },
        "ip_address": "127.0.0.1",
        "created_at": "2024-01-01T00:00:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 50,
      "total": 100,
      "total_pages": 2
    }
  }
}
```

## Error Codes

| Code | Description |
|------|-------------|
| VALIDATION_ERROR | Invalid input data |
| UNAUTHORIZED | Authentication required |
| FORBIDDEN | Insufficient permissions |
| NOT_FOUND | Resource not found |
| CONFLICT | Resource already exists |
| INTERNAL_ERROR | Server error |
| DATABASE_ERROR | Database operation failed |

## Rate Limiting

- Authentication endpoints: 5 requests per minute
- General endpoints: 100 requests per minute
- Export endpoints: 10 requests per hour