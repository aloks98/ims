## ADDED Requirements

### Requirement: Database Schema Creation
The system SHALL create database tables for Entities, Tags, Categories, and Locations with proper relationships.

#### Scenario: Create Entities table
- **WHEN** database migrations are run
- **THEN** the system creates an Entities table with id, name, description, quantity, location_id, and parent_id columns

#### Scenario: Create Tags table
- **WHEN** database migrations are run
- **THEN** the system creates a Tags table with id, name, and color columns

#### Scenario: Create Categories table
- **WHEN** database migrations are run
- **THEN** the system creates a Categories table with id, name, and description columns

#### Scenario: Create Locations table
- **WHEN** database migrations are run
- **THEN** the system creates a Locations table with id, name, and description columns

### Requirement: Table Relationships
The system SHALL define proper relationships between tables using foreign keys and junction tables.

#### Scenario: Create parent-child relationships
- **WHEN** setting up Entities table
- **THEN** the system creates a foreign key constraint from parent_id to Entities.id for hierarchical structure

#### Scenario: Create many-to-many tag relationships
- **WHEN** setting up tag relationships
- **THEN** the system creates an entity_tags junction table linking Entities and Tags tables

#### Scenario: Create many-to-many category relationships
- **WHEN** setting up category relationships
- **THEN** the system creates an entity_categories junction table linking Entities and Categories tables

#### Scenario: Create entity-location relationships
- **WHEN** setting up location relationships
- **THEN** the system creates a foreign key from location_id in Entities to Locations.id

### Requirement: Database Migration System
The system SHALL implement a migration system for schema versioning and updates.

#### Scenario: Run initial migration
- **WHEN** the application starts for the first time
- **THEN** the system runs all pending migrations in order to create the initial schema

#### Scenario: Track migration status
- **WHEN** migrations are executed
- **THEN** the system records migration versions in a migrations table to prevent re-running

#### Scenario: Support migration rollback
- **WHEN** a migration needs to be reverted
- **THEN** the system supports down migrations to undo schema changes

### Requirement: Database Constraints and Indexes
The system SHALL create appropriate constraints and indexes for data integrity and performance.

#### Scenario: Add primary key constraints
- **WHEN** creating tables
- **THEN** the system adds primary key constraints to all tables using UUID columns

#### Scenario: Add foreign key constraints
- **WHEN** defining relationships
- **THEN** the system adds foreign key constraints with appropriate cascade rules

#### Scenario: Add performance indexes
- **WHEN** setting up the schema
- **THEN** the system creates indexes on frequently queried columns like foreign keys and search fields