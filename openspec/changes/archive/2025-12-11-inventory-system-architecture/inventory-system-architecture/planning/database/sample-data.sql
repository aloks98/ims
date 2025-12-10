-- Sample data for testing the inventory management system
-- This file contains INSERT statements to populate the database with test data

-- Insert sample users
INSERT INTO users (email, password_hash, name) VALUES
('admin@home-inventory.local', '$2a$10$example_hash_for_admin', 'Admin User'),
('user@home-inventory.local', '$2a$10$example_hash_for_user', 'Regular User');

-- Insert sample categories
INSERT INTO categories (name, description) VALUES
('Electronics', 'Electronic devices and components'),
('Storage', 'Containers and storage solutions'),
('Cables', 'Various types of cables and adapters'),
('Tools', 'Tools and equipment'),
('Documents', 'Important papers and documents');

-- Insert sample tags
INSERT INTO tags (name, color) VALUES
('fragile', '#ff6b6b'),
('valuable', '#4ecdc4'),
('backup', '#45b7d1'),
('rare', '#f9ca24'),
('new', '#6c5ce7'),
('old', '#a29bfe');

-- Insert sample entities (hierarchical structure)
-- Root level containers
INSERT INTO entities (id, name, description, quantity, location, parent_id, created_by) VALUES
('550e8400-e29b-41d4-a716-446655440001', 'Office Storage', 'Main storage area in office', NULL, 'Office', NULL, (SELECT id FROM users WHERE email = 'admin@home-inventory.local')),
('550e8400-e29b-41d4-a716-446655440002', 'Living Room Cabinet', 'Storage cabinet in living room', NULL, 'Living Room', NULL, (SELECT id FROM users WHERE email = 'admin@home-inventory.local')),
('550e8400-e29b-41d4-a716-446655440003', 'Garage Shelves', 'Metal shelving unit in garage', NULL, 'Garage', NULL, (SELECT id FROM users WHERE email = 'admin@home-inventory.local'));

-- Level 1: Boxes and containers
INSERT INTO entities (id, name, description, quantity, location, parent_id, created_by) VALUES
('550e8400-e29b-41d4-a716-446655440004', 'Electronics Box 1', 'Box for electronic components', NULL, 'Office', '550e8400-e29b-41d4-a716-446655440001', (SELECT id FROM users WHERE email = 'admin@home-inventory.local')),
('550e8400-e29b-41d4-a716-446655440005', 'Cable Organizer', 'Container for various cables', NULL, 'Office', '550e8400-e29b-41d4-a716-446655440001', (SELECT id FROM users WHERE email = 'admin@home-inventory.local')),
('550e8400-e29b-41d4-a716-446655440006', 'Tool Box', 'Portable tool container', NULL, 'Garage', '550e8400-e29b-41d4-a716-446655440003', (SELECT id FROM users WHERE email = 'admin@home-inventory.local'));

-- Level 2: Individual items
INSERT INTO entities (id, name, description, quantity, location, parent_id, created_by) VALUES
('550e8400-e29b-41d4-a716-446655440007', 'Raspberry Pi 4', 'Single-board computer 8GB RAM', 2, 'Electronics Box 1', '550e8400-e29b-41d4-a716-446655440004', (SELECT id FROM users WHERE email = 'admin@home-inventory.local')),
('550e8400-e29b-41d4-a716-446655440008', 'Arduino Uno', 'Microcontroller board', 3, 'Electronics Box 1', '550e8400-e29b-41d4-a716-446655440004', (SELECT id FROM users WHERE email = 'admin@home-inventory.local')),
('550e8400-e29b-41d4-a716-446655440009', 'USB-C Cables', 'USB-C to USB-A cables, 2m length', 5, 'Cable Organizer', '550e8400-e29b-41d4-a716-446655440005', (SELECT id FROM users WHERE email = 'admin@home-inventory.local')),
('550e8400-e29b-41d4-a716-446655440010', 'HDMI Cables', 'High-speed HDMI cables 3m', 3, 'Cable Organizer', '550e8400-e29b-41d4-a716-446655440005', (SELECT id FROM users WHERE email = 'admin@home-inventory.local')),
('550e8400-e29b-41d4-a716-446655440011', 'Screwdriver Set', 'Precision screwdriver set with 20 bits', 1, 'Tool Box', '550e8400-e29b-41d4-a716-446655440006', (SELECT id FROM users WHERE email = 'admin@home-inventory.local'));

-- Assign categories to entities
INSERT INTO entity_categories (entity_id, category_id) VALUES
-- Electronics
('550e8400-e29b-41d4-a716-446655440007', (SELECT id FROM categories WHERE name = 'Electronics')),
('550e8400-e29b-41d4-a716-446655440008', (SELECT id FROM categories WHERE name = 'Electronics')),
-- Storage
('550e8400-e29b-41d4-a716-446655440004', (SELECT id FROM categories WHERE name = 'Storage')),
('550e8400-e29b-41d4-a716-446655440005', (SELECT id FROM categories WHERE name = 'Storage')),
('550e8400-e29b-41d4-a716-446655440006', (SELECT id FROM categories WHERE name = 'Storage')),
-- Cables
('550e8400-e29b-41d4-a716-446655440009', (SELECT id FROM categories WHERE name = 'Cables')),
('550e8400-e29b-41d4-a716-446655440010', (SELECT id FROM categories WHERE name = 'Cables')),
-- Tools
('550e8400-e29b-41d4-a716-446655440011', (SELECT id FROM categories WHERE name = 'Tools'));

-- Assign tags to entities
INSERT INTO entity_tags (entity_id, tag_id) VALUES
-- Valuable items
('550e8400-e29b-41d4-a716-446655440007', (SELECT id FROM tags WHERE name = 'valuable')),
('550e8400-e29b-41d4-a716-446655440008', (SELECT id FROM tags WHERE name = 'valuable')),
-- New items
('550e8400-e29b-41d4-a716-446655440007', (SELECT id FROM tags WHERE name = 'new')),
('550e8400-e29b-41d4-a716-446655440008', (SELECT id FROM tags WHERE name = 'new')),
-- Fragile items
('550e8400-e29b-41d4-a716-446655440007', (SELECT id FROM tags WHERE name = 'fragile')),
('550e8400-e29b-41d4-a716-446655440008', (SELECT id FROM tags WHERE name = 'fragile')),
-- Backup items
('550e8400-e29b-41d4-a716-446655440009', (SELECT id FROM tags WHERE name = 'backup')),
('550e8400-e29b-41d4-a716-446655440010', (SELECT id FROM tags WHERE name = 'backup'));

-- Sample audit logs
INSERT INTO audit_logs (user_id, entity_id, action, new_values, ip_address, user_agent) VALUES
((SELECT id FROM users WHERE email = 'admin@home-inventory.local'), '550e8400-e29b-41d4-a716-446655440001', 'CREATE', '{"name": "Office Storage", "description": "Main storage area in office"}', '127.0.0.1', 'Mozilla/5.0 (Test Browser)'),
((SELECT id FROM users WHERE email = 'admin@home-inventory.local'), '550e8400-e29b-41d4-a716-446655440004', 'CREATE', '{"name": "Electronics Box 1", "description": "Box for electronic components"}', '127.0.0.1', 'Mozilla/5.0 (Test Browser)'),
((SELECT id FROM users WHERE email = 'admin@home-inventory.local'), '550e8400-e29b-41d4-a716-446655440007', 'CREATE', '{"name": "Raspberry Pi 4", "description": "Single-board computer 8GB RAM", "quantity": 2}', '127.0.0.1', 'Mozilla/5.0 (Test Browser)');