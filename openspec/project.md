# Project Context

## Purpose
A simple inventory management system built with spec-driven development using OpenSpec. The system will handle inventory tracking, management, and reporting with a Go backend and React frontend.

## Tech Stack

### Backend
- **Go**: Backend programming language
- **PostgreSQL**: Primary database
- **Docker**: Containerization for deployment

### Frontend
- **React**: Frontend framework
- **@e412/titanium**: UI component library
- **TypeScript**: Type-safe JavaScript development

### DevOps & Tooling
- **Docker Compose**: Service orchestration
- **OpenSpec**: Specification-driven development workflow
- **Git**: Version control

## Project Conventions

### Backend Code Style
- Follow Go best practices and standard project structure
- Always follow DRY (Don't Repeat Yourself) principles
- Use helper functions for common operations
- Implement standard response formats for all API endpoints
- Never hardcode response structures - use reusable types/structs
- Use middleware for common tasks (logging, authentication, CORS, etc.)
- Add comprehensive tests for all major functionalities

### Frontend Code Style
- Use functional components and React hooks exclusively
- Follow React best practices for project structure
- Use Context API or state management libraries like Zustand
- Ensure responsive design for different screen sizes
- Add tests for all major functionalities
- Follow TypeScript best practices for type safety

### Architecture Patterns
- **Spec-driven development**: All changes start as proposals
- **Three-stage workflow**: Create → Implement → Archive
- **Capability-based organization**: Single focused capability per spec
- **Delta-based changes**: ADDED/MODIFIED/REMOVED/RENAMED requirements
- **RESTful API design** for backend services
- **Component-based architecture** for frontend
- **Containerized deployment** with Docker

### Testing Strategy
- **Backend**: Unit tests for business logic, integration tests for API endpoints
- **Frontend**: Component tests, integration tests for user flows
- **OpenSpec**: Validate all proposals with `openspec validate --strict`
- Every requirement must have at least one scenario
- Scenarios use exact format: `#### Scenario: Name`
- Use `--json` flags for machine-readable validation output

### Git Workflow
- Git repository initialized for version control
- Follow OpenSpec's change management workflow alongside git
- Changes tracked in `openspec/changes/` directory
- Archived changes moved to `openspec/changes/archive/`
- Commit changes after proposal approval and implementation
- Use descriptive commit messages referencing change IDs

### Deployment Strategy
- Create separate Dockerfiles for backend and frontend
- Use docker-compose for multi-service orchestration
- Implement proper environment variable management
- Support multiple environments (development, staging, production)
- Use container orchestration best practices

## Domain Context
This is an inventory management system focused on:
- Product catalog management
- Stock level tracking and monitoring
- Order processing and fulfillment
- Reporting and analytics
- User authentication and authorization
- Multi-tenant support (if applicable)

## Important Constraints
- All changes must follow OpenSpec format exactly
- No implementation without approved proposal
- Every requirement needs scenarios with WHEN/THEN format
- Use SHALL/MUST for normative requirements
- Keep changes simple (<100 lines of new code default)
- Backend must follow Go best practices and standard project layout
- Frontend must use functional components and proper state management
- All API responses must use standard formats
- Comprehensive testing required for all features
- Container-based deployment is mandatory

## External Dependencies
- **@opencode-ai/plugin**: Core OpenSpec plugin functionality
- **@opencode-ai/sdk**: OpenSpec SDK for integrations
- **Zod**: Schema validation for type safety
- **PostgreSQL**: Primary database for inventory data
- **@e412/titanium**: UI component library for frontend
- **Docker**: Containerization platform
- **Docker Compose**: Multi-container orchestration
