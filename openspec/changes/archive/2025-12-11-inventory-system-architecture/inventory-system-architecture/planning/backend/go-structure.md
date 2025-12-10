# Go Backend Project Structure

## Project Layout

```
inventory-management/
├── cmd/
│   └── server/
│       └── main.go                 # Application entry point
├── internal/
│   ├── api/
│   │   ├── handlers/               # HTTP handlers
│   │   │   ├── auth.go
│   │   │   ├── entities.go
│   │   │   ├── categories.go
│   │   │   ├── tags.go
│   │   │   ├── reports.go
│   │   │   └── audit.go
│   │   ├── middleware/             # HTTP middleware
│   │   │   ├── auth.go
│   │   │   ├── cors.go
│   │   │   ├── logging.go
│   │   │   ├── recovery.go
│   │   │   └── ratelimit.go
│   │   └── routes/                 # Route definitions
│   │       └── routes.go
│   ├── config/                     # Configuration management
│   │   └── config.go
│   ├── database/                   # Database layer
│   │   ├── migrations/             # Database migrations
│   │   │   ├── 001_initial_schema.up.sql
│   │   │   ├── 001_initial_schema.down.sql
│   │   │   └── migrations.go
│   │   ├── queries/                # SQL queries
│   │   │   ├── entities.sql
│   │   │   ├── users.sql
│   │   │   ├── categories.sql
│   │   │   ├── tags.sql
│   │   │   └── audit.sql
│   │   └── db.go                  # Database connection
│   ├── models/                     # Data models
│   │   ├── user.go
│   │   ├── entity.go
│   │   ├── category.go
│   │   ├── tag.go
│   │   └── audit.go
│   ├── services/                   # Business logic
│   │   ├── auth.go
│   │   ├── entities.go
│   │   ├── categories.go
│   │   ├── tags.go
│   │   ├── reports.go
│   │   └── audit.go
│   └── utils/                      # Utility functions
│       ├── jwt.go
│       ├── password.go
│       ├── validation.go
│       └── response.go
├── pkg/                            # Public packages
│   └── logger/
│       └── logger.go
├── scripts/                        # Build and deployment scripts
│   ├── build.sh
│   ├── migrate.sh
│   └── seed.sh
├── configs/                        # Configuration files
│   ├── config.yaml
│   ├── config.dev.yaml
│   └── config.prod.yaml
├── docs/                           # Documentation
│   └── api.md
├── tests/                          # Tests
│   ├── integration/
│   └── unit/
├── go.mod
├── go.sum
├── Dockerfile
├── docker-compose.yml
└── README.md
```

## Core Components

### 1. Main Application (cmd/server/main.go)

```go
package main

import (
    "context"
    "log"
    "net/http"
    "os"
    "os/signal"
    "syscall"
    "time"

    "github.com/gin-gonic/gin"
    "inventory-management/internal/api/routes"
    "inventory-management/internal/config"
    "inventory-management/internal/database"
    "inventory-management/pkg/logger"
)

func main() {
    // Load configuration
    cfg := config.Load()
    
    // Initialize logger
    logger.Init(cfg.LogLevel)
    
    // Initialize database
    db, err := database.Connect(cfg.Database)
    if err != nil {
        log.Fatal("Failed to connect to database:", err)
    }
    defer db.Close()
    
    // Run migrations
    if err := database.RunMigrations(db); err != nil {
        log.Fatal("Failed to run migrations:", err)
    }
    
    // Setup router
    router := gin.New()
    routes.Setup(router, db, cfg)
    
    // Start server
    srv := &http.Server{
        Addr:    ":" + cfg.Port,
        Handler: router,
    }
    
    go func() {
        if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
            log.Fatal("Server failed to start:", err)
        }
    }()
    
    // Graceful shutdown
    quit := make(chan os.Signal, 1)
    signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
    <-quit
    
    ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
    defer cancel()
    
    if err := srv.Shutdown(ctx); err != nil {
        log.Fatal("Server forced to shutdown:", err)
    }
}
```

### 2. Configuration (internal/config/config.go)

```go
package config

import (
    "os"
    "strconv"
)

type Config struct {
    Port     string
    LogLevel string
    Database DatabaseConfig
    JWT      JWTConfig
}

type DatabaseConfig struct {
    Host     string
    Port     string
    User     string
    Password string
    DBName   string
    SSLMode  string
}

type JWTConfig struct {
    Secret     string
    Expiration int // hours
}

func Load() *Config {
    return &Config{
        Port:     getEnv("PORT", "8080"),
        LogLevel: getEnv("LOG_LEVEL", "info"),
        Database: DatabaseConfig{
            Host:     getEnv("DB_HOST", "localhost"),
            Port:     getEnv("DB_PORT", "5432"),
            User:     getEnv("DB_USER", "postgres"),
            Password: getEnv("DB_PASSWORD", ""),
            DBName:   getEnv("DB_NAME", "inventory"),
            SSLMode:  getEnv("DB_SSLMODE", "disable"),
        },
        JWT: JWTConfig{
            Secret:     getEnv("JWT_SECRET", "your-secret-key"),
            Expiration: getEnvInt("JWT_EXPIRATION", 24),
        },
    }
}

func getEnv(key, defaultValue string) string {
    if value := os.Getenv(key); value != "" {
        return value
    }
    return defaultValue
}

func getEnvInt(key string, defaultValue int) int {
    if value := os.Getenv(key); value != "" {
        if intValue, err := strconv.Atoi(value); err == nil {
            return intValue
        }
    }
    return defaultValue
}
```

### 3. Database Layer (internal/database/db.go)

```go
package database

import (
    "database/sql"
    "fmt"
    
    _ "github.com/lib/pq"
)

type DB struct {
    *sql.DB
}

func Connect(cfg DatabaseConfig) (*DB, error) {
    dsn := fmt.Sprintf(
        "host=%s port=%s user=%s password=%s dbname=%s sslmode=%s",
        cfg.Host, cfg.Port, cfg.User, cfg.Password, cfg.DBName, cfg.SSLMode,
    )
    
    db, err := sql.Open("postgres", dsn)
    if err != nil {
        return nil, err
    }
    
    if err := db.Ping(); err != nil {
        return nil, err
    }
    
    return &DB{db}, nil
}

func (db *DB) Close() error {
    return db.DB.Close()
}
```

### 4. Models (internal/models/entity.go)

```go
package models

import (
    "database/sql/driver"
    "encoding/json"
    "time"
    
    "github.com/google/uuid"
)

// Entity represents an inventory item
type Entity struct {
    ID          uuid.UUID  `json:"id" db:"id"`
    Name        string     `json:"name" db:"name"`
    Description *string    `json:"description" db:"description"`
    Quantity    *int       `json:"quantity" db:"quantity"`
    Location    *string    `json:"location" db:"location"`
    ParentID    *uuid.UUID `json:"parent_id" db:"parent_id"`
    CreatedBy   uuid.UUID  `json:"created_by" db:"created_by"`
    CreatedAt   time.Time  `json:"created_at" db:"created_at"`
    UpdatedAt   time.Time  `json:"updated_at" db:"updated_at"`
    
    // Relations
    Categories []Category `json:"categories,omitempty"`
    Tags       []Tag       `json:"tags,omitempty"`
    Children   []Entity    `json:"children,omitempty"`
}

// Category represents an entity category
type Category struct {
    ID          uuid.UUID `json:"id" db:"id"`
    Name        string    `json:"name" db:"name"`
    Description *string   `json:"description" db:"description"`
    CreatedAt   time.Time `json:"created_at" db:"created_at"`
    UpdatedAt   time.Time `json:"updated_at" db:"updated_at"`
}

// Tag represents an entity tag
type Tag struct {
    ID        uuid.UUID `json:"id" db:"id"`
    Name      string    `json:"name" db:"name"`
    Color     *string   `json:"color" db:"color"`
    CreatedAt time.Time `json:"created_at" db:"created_at"`
}

// User represents a system user
type User struct {
    ID          uuid.UUID `json:"id" db:"id"`
    Email       string    `json:"email" db:"email"`
    Name        string    `json:"name" db:"name"`
    CreatedAt   time.Time `json:"created_at" db:"created_at"`
    UpdatedAt   time.Time `json:"updated_at" db:"updated_at"`
}

// AuditLog represents an audit log entry
type AuditLog struct {
    ID        uuid.UUID          `json:"id" db:"id"`
    UserID    uuid.UUID          `json:"user_id" db:"user_id"`
    EntityID  *uuid.UUID         `json:"entity_id" db:"entity_id"`
    Action    string             `json:"action" db:"action"`
    OldValues *JSON              `json:"old_values" db:"old_values"`
    NewValues *JSON              `json:"new_values" db:"new_values"`
    IPAddress *string            `json:"ip_address" db:"ip_address"`
    UserAgent *string            `json:"user_agent" db:"user_agent"`
    CreatedAt time.Time          `json:"created_at" db:"created_at"`
    
    // Relations
    User  *User   `json:"user,omitempty"`
    Entity *Entity `json:"entity,omitempty"`
}

// JSON type for storing JSONB data
type JSON map[string]interface{}

func (j JSON) Value() (driver.Value, error) {
    return json.Marshal(j)
}

func (j *JSON) Scan(value interface{}) error {
    if value == nil {
        *j = make(JSON)
        return nil
    }
    
    switch v := value.(type) {
    case []byte:
        return json.Unmarshal(v, j)
    case string:
        return json.Unmarshal([]byte(v), j)
    }
    return nil
}
```

### 5. Service Layer (internal/services/entities.go)

```go
package services

import (
    "database/sql"
    "fmt"
    
    "github.com/google/uuid"
    "inventory-management/internal/database"
    "inventory-management/internal/models"
)

type EntityService struct {
    db *database.DB
}

func NewEntityService(db *database.DB) *EntityService {
    return &EntityService{db: db}
}

func (s *EntityService) Create(entity *models.Entity) error {
    query := `
        INSERT INTO entities (id, name, description, quantity, location, parent_id, created_by)
        VALUES ($1, $2, $3, $4, $5, $6, $7)
    `
    
    _, err := s.db.Exec(query, 
        entity.ID, entity.Name, entity.Description, 
        entity.Quantity, entity.Location, entity.ParentID, entity.CreatedBy)
    
    return err
}

func (s *EntityService) GetByID(id uuid.UUID) (*models.Entity, error) {
    query := `
        SELECT id, name, description, quantity, location, parent_id, created_by, created_at, updated_at
        FROM entities
        WHERE id = $1
    `
    
    entity := &models.Entity{}
    err := s.db.QueryRow(query, id).Scan(
        &entity.ID, &entity.Name, &entity.Description,
        &entity.Quantity, &entity.Location, &entity.ParentID,
        &entity.CreatedBy, &entity.CreatedAt, &entity.UpdatedAt,
    )
    
    if err != nil {
        return nil, err
    }
    
    return entity, nil
}

func (s *EntityService) GetHierarchy(rootID uuid.UUID) ([]models.Entity, error) {
    query := `SELECT * FROM get_entity_hierarchy($1)`
    
    rows, err := s.db.Query(query, rootID)
    if err != nil {
        return nil, err
    }
    defer rows.Close()
    
    var entities []models.Entity
    for rows.Next() {
        var entity models.Entity
        var level int
        err := rows.Scan(
            &entity.ID, &entity.Name, &entity.Description,
            &entity.Quantity, &entity.Location, &entity.ParentID,
            &entity.CreatedBy, &entity.CreatedAt, &entity.UpdatedAt, &level,
        )
        if err != nil {
            return nil, err
        }
        entities = append(entities, entity)
    }
    
    return entities, nil
}
```

## Key Dependencies

### go.mod
```go
module inventory-management

go 1.21

require (
    github.com/gin-gonic/gin v1.9.1
    github.com/google/uuid v1.3.0
    github.com/lib/pq v1.10.9
    github.com/golang-jwt/jwt/v5 v5.0.0
    golang.org/x/crypto v0.12.0
    github.com/go-playground/validator/v10 v10.15.1
)
```

## Development Workflow

### 1. Database Migrations
- Use SQL files in `internal/database/migrations/`
- Up/down migrations for version control
- Auto-run on application startup

### 2. Testing Strategy
- Unit tests for services and models
- Integration tests for API endpoints
- Database tests with test containers

### 3. Build Process
- Single binary output
- Environment-based configuration
- Docker multi-stage builds

### 4. Error Handling
- Consistent error responses
- Proper logging
- Graceful degradation

This structure follows Go best practices with clear separation of concerns, dependency injection, and testability.