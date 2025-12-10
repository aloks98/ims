# Change: Inventory Management System Architecture

## Why
Create a simple home inventory management system to track personal tech inventory with hierarchical organization, supporting containers (boxes) and items with flexible categorization and location tracking.

## What Changes
- Add core inventory management capability with hierarchical entities
- Add user management for system access
- Add reporting capability for inventory insights
- Add audit logging for change tracking
- **BREAKING**: Initial system architecture - no existing functionality to break

## Impact
- Affected specs: New capabilities (inventory-management, user-management, reporting, audit-logging)
- Affected code: New Go backend, React frontend, PostgreSQL database
- Database schema: New tables for entities, users, categories, tags, audit logs
- API endpoints: New RESTful endpoints for all capabilities