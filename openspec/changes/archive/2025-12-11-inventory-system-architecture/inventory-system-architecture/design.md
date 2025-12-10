## Context
Building a simple home inventory management system for personal tech inventory. The system needs to support hierarchical organization where containers (boxes) can hold other containers or items. This is for personal home use, so simplicity and maintainability are prioritized over enterprise features.

## Goals / Non-Goals
- Goals: Simple hierarchical inventory tracking, basic user authentication, container/item organization, location tracking, basic reporting
- Non-Goals: Multi-tenant support, complex permissions, real-time synchronization, mobile apps, barcode scanning

## Decisions

### Database Design
- Decision: Use PostgreSQL with self-referencing entity structure for hierarchy
- Rationale: PostgreSQL provides robust JSON support, referential integrity, and is well-suited for hierarchical data
- Alternatives considered: SQLite (simpler but less scalable), MongoDB (NoSQL approach but relational fits better)

### Entity Hierarchy
- Decision: Self-referencing `parent_id` in entities table
- Rationale: Simple to implement, allows unlimited nesting depth, easy to query with recursive CTEs
- Alternatives considered: Closure table (more complex), nested sets (complex updates), materialized path (query complexity)

### API Design
- Decision: RESTful API with standard HTTP methods and status codes
- Rationale: Well-understood pattern, easy to consume from React frontend, good tooling support
- Alternatives considered: GraphQL (overkill for simple system), gRPC (unnecessary complexity)

### Authentication
- Decision: Simple JWT-based authentication with email/password
- Rationale: Sufficient for home use, stateless, easy to implement in Go and React
- Alternatives considered: OAuth (overkill), session-based (state management complexity)

### Frontend Architecture
- Decision: React with functional components and Zustand for state management
- Rationale: Zustand is simpler than Redux for this use case, functional components align with modern React practices
- Alternatives considered: Redux (overkill), Context API only (prop drilling issues), Vue.js (different ecosystem)

## Risks / Trade-offs
- [Performance] Deep hierarchies may slow down queries → Mitigation: Use database indexes and query optimization
- [Complexity] Recursive queries can be complex → Mitigation: Use well-tested database patterns
- [Data integrity] Orphaned entities possible → Mitigation: Database constraints and application-level validation
- [Security] Simple authentication may be insufficient → Mitigation: Password hashing, JWT expiration, secure storage

## Migration Plan
1. Set up database schema with entities, users, categories, tags, audit_logs tables
2. Create Go backend with basic CRUD operations
3. Implement authentication middleware
4. Create React frontend with entity management UI
5. Add reporting and audit logging features
6. Set up Docker containers and docker-compose
7. Initial data import and testing

## Open Questions
- Should we support file attachments for entities (photos, receipts)?
- Do we need depreciation/asset value tracking?
- Should we implement search functionality from the start?
- Do we need backup/restore features?