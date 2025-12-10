-- Inventory Management System Database Schema
-- PostgreSQL Schema for hierarchical inventory tracking

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table for authentication
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Categories table for organizing entities
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tags table for flexible labeling
CREATE TABLE tags (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) UNIQUE NOT NULL,
    color VARCHAR(7), -- Hex color code for UI
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Main entities table with hierarchical structure
CREATE TABLE entities (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    quantity INTEGER, -- NULL for non-countable items like boxes
    location VARCHAR(255),
    parent_id UUID REFERENCES entities(id) ON DELETE CASCADE,
    created_by UUID NOT NULL REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Junction table for entity-category relationships
CREATE TABLE entity_categories (
    entity_id UUID NOT NULL REFERENCES entities(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    PRIMARY KEY (entity_id, category_id)
);

-- Junction table for entity-tag relationships
CREATE TABLE entity_tags (
    entity_id UUID NOT NULL REFERENCES entities(id) ON DELETE CASCADE,
    tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    PRIMARY KEY (entity_id, tag_id)
);

-- Audit log table for tracking changes
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id),
    entity_id UUID REFERENCES entities(id),
    action VARCHAR(50) NOT NULL, -- 'CREATE', 'UPDATE', 'DELETE'
    old_values JSONB, -- Previous state for updates
    new_values JSONB, -- New state for creates/updates
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- User sessions table for authentication management
CREATE TABLE user_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(255) NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_used_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for performance
CREATE INDEX idx_entities_parent_id ON entities(parent_id);
CREATE INDEX idx_entities_created_by ON entities(created_by);
CREATE INDEX idx_entities_location ON entities(location);
CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_entity_id ON audit_logs(entity_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);
CREATE INDEX idx_user_sessions_user_id ON user_sessions(user_id);
CREATE INDEX idx_user_sessions_token_hash ON user_sessions(token_hash);
CREATE INDEX idx_entity_categories_entity_id ON entity_categories(entity_id);
CREATE INDEX idx_entity_categories_category_id ON entity_categories(category_id);
CREATE INDEX idx_entity_tags_entity_id ON entity_tags(entity_id);
CREATE INDEX idx_entity_tags_tag_id ON entity_tags(tag_id);

-- Trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_entities_updated_at BEFORE UPDATE ON entities
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Recursive function to get entity hierarchy
CREATE OR REPLACE FUNCTION get_entity_hierarchy(entity_id UUID)
RETURNS TABLE(
    id UUID,
    name VARCHAR(255),
    description TEXT,
    quantity INTEGER,
    location VARCHAR(255),
    parent_id UUID,
    level INTEGER
) AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE entity_tree AS (
        -- Base case: the starting entity
        SELECT 
            e.id,
            e.name,
            e.description,
            e.quantity,
            e.location,
            e.parent_id,
            0 as level
        FROM entities e
        WHERE e.id = entity_id
        
        UNION ALL
        
        -- Recursive case: get all children
        SELECT 
            e.id,
            e.name,
            e.description,
            e.quantity,
            e.location,
            e.parent_id,
            et.level + 1
        FROM entities e
        INNER JOIN entity_tree et ON e.parent_id = et.id
    )
    SELECT * FROM entity_tree ORDER BY level, name;
END;
$$ LANGUAGE plpgsql;

-- Function to get full path of an entity
CREATE OR REPLACE FUNCTION get_entity_path(entity_id UUID)
RETURNS TABLE(
    id UUID,
    name VARCHAR(255),
    level INTEGER
) AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE entity_path AS (
        -- Base case: the target entity
        SELECT 
            e.id,
            e.name,
            0 as level
        FROM entities e
        WHERE e.id = entity_id
        
        UNION ALL
        
        -- Recursive case: go up the hierarchy
        SELECT 
            e.id,
            e.name,
            ep.level + 1
        FROM entities e
        INNER JOIN entity_path ep ON e.id = ep.parent_id
        WHERE ep.level < 10 -- Prevent infinite loops
    )
    SELECT * FROM entity_path ORDER BY level DESC;
END;
$$ LANGUAGE plpgsql;