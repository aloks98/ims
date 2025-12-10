## ADDED Requirements

### Requirement: Inventory Summary Reports
The system SHALL generate summary reports of inventory items and their quantities.

#### Scenario: Total inventory count
- **WHEN** user requests a total inventory summary
- **THEN** the system returns counts of total entities, categories, and total quantities of countable items

#### Scenario: Category breakdown
- **WHEN** user requests a category breakdown report
- **THEN** the system returns item counts and quantities grouped by category

#### Scenario: Location summary
- **WHEN** user requests a location-based summary
- **THEN** the system returns inventory counts and quantities grouped by storage location

### Requirement: Hierarchical Reports
The system SHALL provide reports showing the hierarchical structure of inventory.

#### Scenario: Tree view report
- **WHEN** user requests a hierarchical tree report
- **THEN** the system returns the complete entity tree with indentation showing parent-child relationships

#### Scenario: Container contents
- **WHEN** user requests contents of a specific container
- **THEN** the system returns all items directly and indirectly contained within that container

### Requirement: Search and Filter Reports
The system SHALL provide search and filtering capabilities for inventory reports.

#### Scenario: Search by name or description
- **WHEN** user searches for entities by name or description keywords
- **THEN** the system returns all entities matching the search criteria

#### Scenario: Filter by tags
- **WHEN** user filters entities by specific tags
- **THEN** the system returns only entities that have all specified tags

#### Scenario: Combined search
- **WHEN** user applies multiple search criteria (name, category, location, tags)
- **THEN** the system returns entities matching all specified criteria

### Requirement: Export Functionality
The system SHALL allow users to export reports in common formats.

#### Scenario: Export to CSV
- **WHEN** user requests to export a report to CSV format
- **THEN** the system generates and downloads a CSV file with the report data

#### Scenario: Export to JSON
- **WHEN** user requests to export data to JSON format
- **THEN** the system generates and downloads a JSON file with the structured data