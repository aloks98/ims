# Entity Relationship Diagram

## Database Schema Overview

The inventory management system uses a relational database design with the following key entities:

### Core Tables

#### Users
- **Purpose**: User authentication and management
- **Key Fields**: id (UUID), email, password_hash, name
- **Relationships**: One-to-many with entities (created_by), audit_logs, user_sessions

#### Entities
- **Purpose**: Main inventory items with hierarchical structure
- **Key Fields**: id (UUID), name, description, quantity, location, parent_id (self-referencing)
- **Relationships**: 
  - Self-referencing: parent_id → entities.id (hierarchical structure)
  - Many-to-many: categories, tags
  - Foreign keys: created_by → users.id

#### Categories
- **Purpose**: Organize entities into logical groups
- **Key Fields**: id (UUID), name, description
- **Relationships**: Many-to-many with entities via entity_categories

#### Tags
- **Purpose**: Flexible labeling system for entities
- **Key Fields**: id (UUID), name, color
- **Relationships**: Many-to-many with entities via entity_tags

#### Audit Logs
- **Purpose**: Track all changes to entities and user activities
- **Key Fields**: id (UUID), user_id, entity_id, action, old_values, new_values
- **Relationships**: Foreign keys to users and entities

#### User Sessions
- **Purpose**: Manage authentication sessions
- **Key Fields**: id (UUID), user_id, token_hash, expires_at
- **Relationships**: Foreign key to users

## Relationship Types

### Hierarchical Structure
```
Entities (self-referencing)
├── parent_id → entities.id
└── Recursive queries for tree operations
```

### Many-to-Many Relationships
```
Entities ←→ Categories
├── entity_categories (junction table)
└── entity_tags (junction table)

Entities ←→ Tags
├── entity_tags (junction table)
└── Supports multiple tags per entity
```

### One-to-Many Relationships
```
Users → Entities (created_by)
Users → Audit Logs
Users → User Sessions
```

## Key Design Decisions

### 1. Hierarchical Entity Structure
- **Pattern**: Self-referencing foreign key (parent_id)
- **Benefits**: Unlimited nesting depth, simple queries
- **Implementation**: Recursive CTEs for tree operations

### 2. UUID Primary Keys
- **Pattern**: All tables use UUID primary keys
- **Benefits**: Global uniqueness, security (no sequential IDs)
- **Implementation**: PostgreSQL uuid-ossp extension

### 3. Audit Trail Design
- **Pattern**: JSONB for old_values and new_values
- **Benefits**: Flexible schema, efficient storage, queryable
- **Implementation**: Trigger-based logging for automatic capture

### 4. Flexible Categorization
- **Pattern**: Many-to-many relationships for categories and tags
- **Benefits**: Entity can belong to multiple categories, multiple tags
- **Implementation**: Junction tables with proper constraints

## Indexing Strategy

### Performance Indexes
- `entities(parent_id)`: Fast hierarchical queries
- `entities(created_by)`: User-specific queries
- `entities(location)`: Location-based filtering
- `audit_logs(user_id, created_at)`: User activity reports
- `entity_categories(entity_id, category_id)`: Category filtering
- `entity_tags(entity_id, tag_id)`: Tag filtering

### Database Functions
- `get_entity_hierarchy()`: Recursive tree traversal
- `get_entity_path()`: Path from root to specific entity
- `update_updated_at_column()`: Automatic timestamp updates

## Data Integrity

### Constraints
- Foreign key constraints with CASCADE deletes
- Unique constraints on emails, tag names
- NOT NULL constraints on critical fields

### Triggers
- Automatic updated_at timestamp management
- (Future) Audit logging triggers for automatic change capture

## Query Patterns

### Common Operations
1. **Get full entity tree**: Recursive CTE starting from root entities
2. **Get entity path**: Recursive CTE traversing up to root
3. **Search entities**: Full-text search on name/description with filters
4. **Audit reports**: Time-based queries with user/entity filtering
5. **Category/Tag filtering**: JOIN through junction tables

### Performance Considerations
- Recursive queries limited to reasonable depth (level < 10)
- JSONB fields indexed for audit log queries
- Proper indexing for common filter combinations