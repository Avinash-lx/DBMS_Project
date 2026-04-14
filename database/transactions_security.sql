-- =====================================================
-- DISASTER MANAGEMENT SYSTEM - TCL & DCL
-- =====================================================

-- =====================================================
-- TRANSACTION CONTROL LANGUAGE (TCL)
-- =====================================================

-- -----------------------------------------------------
-- EXAMPLE 1: Complete Assignment Transaction
-- Demonstrates ACID properties
-- -----------------------------------------------------

-- Transaction with Rollback on Error
BEGIN;

-- Set isolation level for this transaction
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- Step 1: Create the evacuation request
INSERT INTO Evacuation_Request (person_id, disaster_id, priority_level, status, description)
VALUES (1, 1, 'High', 'Pending', 'New emergency evacuation needed');

-- Savepoint after request creation
SAVEPOINT after_request_created;

-- Step 2: Assign volunteer and center
UPDATE Evacuation_Request
SET 
    assigned_volunteer_id = 1,
    assigned_center_id = 1,
    assigned_by = 1,
    assigned_at = CURRENT_TIMESTAMP,
    status = 'Assigned'
WHERE request_id = currval('evacuation_request_request_id_seq');

-- Savepoint after assignment
SAVEPOINT after_assignment;

-- Step 3: Update volunteer status
UPDATE Volunteer
SET availability = 'Busy'
WHERE volunteer_id = 1;

-- Step 4: Update relief center capacity
UPDATE Relief_Center
SET available_capacity = available_capacity - 1
WHERE center_id = 1;

-- Step 5: Create assignment record
INSERT INTO Assignment (request_id, volunteer_id, center_id, admin_id, assigned_at, status)
VALUES (
    currval('evacuation_request_request_id_seq'),
    1, 1, 1, CURRENT_TIMESTAMP, 'Active'
);

-- If everything is successful, commit
COMMIT;

-- -----------------------------------------------------
-- EXAMPLE 2: Transaction with Rollback
-- -----------------------------------------------------

BEGIN;

-- Try to update center capacity
UPDATE Relief_Center
SET available_capacity = available_capacity - 10
WHERE center_id = 1;

-- Check if capacity went negative
DO $$
DECLARE
    v_capacity INTEGER;
BEGIN
    SELECT available_capacity INTO v_capacity
    FROM Relief_Center WHERE center_id = 1;
    
    IF v_capacity < 0 THEN
        -- Capacity would go negative, rollback
        RAISE EXCEPTION 'Insufficient capacity at center';
    END IF;
END $$;

-- If we reach here, commit
COMMIT;

-- If exception raised, transaction will rollback automatically

-- -----------------------------------------------------
-- EXAMPLE 3: Complex Multi-Step Transaction
-- Reassign volunteer from one request to another
-- -----------------------------------------------------

BEGIN;

-- Lock the records we're going to modify
SELECT * FROM Evacuation_Request 
WHERE request_id IN (1, 2) 
FOR UPDATE;

SELECT * FROM Volunteer 
WHERE volunteer_id = 3 
FOR UPDATE;

-- Step 1: Complete old assignment
UPDATE Evacuation_Request
SET status = 'Completed', completed_at = CURRENT_TIMESTAMP
WHERE request_id = 1;

UPDATE Assignment
SET status = 'Completed', completed_at = CURRENT_TIMESTAMP
WHERE request_id = 1 AND status = 'Active';

-- Step 2: Create new assignment
INSERT INTO Evacuation_Request (person_id, disaster_id, priority_level, status, assigned_volunteer_id, assigned_center_id, assigned_by, assigned_at)
VALUES (3, 1, 'Critical', 'Assigned', 3, 2, 1, CURRENT_TIMESTAMP);

INSERT INTO Assignment (request_id, volunteer_id, center_id, admin_id, assigned_at, status)
VALUES (currval('evacuation_request_request_id_seq'), 3, 2, 1, CURRENT_TIMESTAMP, 'Active');

-- Step 3: Update center capacity (old center +1, new center -1)
UPDATE Relief_Center SET available_capacity = available_capacity + 1 WHERE center_id = 1;
UPDATE Relief_Center SET available_capacity = available_capacity - 1 WHERE center_id = 2;

COMMIT;

-- -----------------------------------------------------
-- EXAMPLE 4: Transaction with Savepoints
-- Cancel part of the work without rolling back everything
-- -----------------------------------------------------

BEGIN;

-- Step 1: Create multiple requests
INSERT INTO Evacuation_Request (person_id, disaster_id, priority_level, status, description)
VALUES (1, 1, 'High', 'Pending', 'Request 1');

SAVEPOINT after_first_request;

INSERT INTO Evacuation_Request (person_id, disaster_id, priority_level, status, description)
VALUES (2, 1, 'Medium', 'Pending', 'Request 2');

SAVEPOINT after_second_request;

INSERT INTO Evacuation_Request (person_id, disaster_id, priority_level, status, description)
VALUES (3, 1, 'Low', 'Pending', 'Request 3');

-- Oops, we don't need the third request
ROLLBACK TO SAVEPOINT after_second_request;

-- First two requests remain, third is rolled back
COMMIT;

-- -----------------------------------------------------
-- EXAMPLE 5: Concurrent Transaction Handling
-- Using explicit locking to prevent conflicts
-- -----------------------------------------------------

-- Transaction A (Admin 1 trying to assign Volunteer 5)
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- Lock the volunteer record
SELECT * FROM Volunteer 
WHERE volunteer_id = 5 
FOR UPDATE;

-- Check availability
-- (If another transaction has locked this, we'll wait here)

-- Proceed with assignment only if available
UPDATE Volunteer SET availability = 'Busy' WHERE volunteer_id = 5 AND availability = 'Available';

-- If update affected 0 rows, volunteer was already assigned
-- Rollback and notify admin

-- Otherwise, complete the assignment
INSERT INTO Evacuation_Request (...) VALUES (...);

COMMIT;

-- Transaction B (Admin 2 trying to assign same Volunteer 5)
-- This will wait at the FOR UPDATE until Transaction A commits or rolls back
-- If A commits and volunteer is now Busy, B will see that and handle appropriately

-- =====================================================
-- DATA CONTROL LANGUAGE (DCL)
-- =====================================================

-- Create roles for different user types
CREATE ROLE disaster_admin;
CREATE ROLE disaster_coordinator;
CREATE ROLE disaster_viewer;
CREATE ROLE rescue_volunteer;

-- -----------------------------------------------------
-- GRANT PRIVILEGES TO ROLES
-- -----------------------------------------------------

-- Admin: Full access
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO disaster_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO disaster_admin;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO disaster_admin;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO disaster_admin;

-- Coordinator: Can manage requests, assignments, view everything
GRANT SELECT, INSERT, UPDATE ON Evacuation_Request TO disaster_coordinator;
GRANT SELECT, INSERT, UPDATE ON Assignment TO disaster_coordinator;
GRANT SELECT, UPDATE (availability, total_assignments) ON Volunteer TO disaster_coordinator;
GRANT SELECT, UPDATE (available_capacity) ON Relief_Center TO disaster_coordinator;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO disaster_coordinator;
GRANT EXECUTE ON PROCEDURE assign_volunteer_to_request TO disaster_coordinator;
GRANT EXECUTE ON PROCEDURE complete_evacuation_request TO disaster_coordinator;
GRANT EXECUTE ON PROCEDURE cancel_assignment TO disaster_coordinator;

-- Viewer: Read-only access to all data
GRANT SELECT ON ALL TABLES IN SCHEMA public TO disaster_viewer;
GRANT EXECUTE ON FUNCTION get_dashboard_statistics TO disaster_viewer;
GRANT EXECUTE ON FUNCTION get_nearest_relief_center TO disaster_viewer;

-- Volunteer: Can view their own assignments, update their status
GRANT SELECT ON Assignment TO rescue_volunteer;
GRANT SELECT ON Evacuation_Request TO rescue_volunteer;
GRANT SELECT ON Affected_Person TO rescue_volunteer;
GRANT SELECT ON Relief_Center TO rescue_volunteer;
GRANT SELECT ON Volunteer TO rescue_volunteer;
GRANT UPDATE (availability) ON Volunteer TO rescue_volunteer;
GRANT EXECUTE ON FUNCTION get_volunteer_workload TO rescue_volunteer;

-- -----------------------------------------------------
-- CREATE USERS AND ASSIGN ROLES
-- -----------------------------------------------------

-- Create users (in production, use strong passwords)
CREATE USER admin_john WITH PASSWORD 'secure_password_123';
CREATE USER coordinator_sarah WITH PASSWORD 'secure_password_456';
CREATE USER viewer_public WITH PASSWORD 'secure_password_789';
CREATE USER volunteer_alex WITH PASSWORD 'secure_password_000';

-- Assign roles to users
GRANT disaster_admin TO admin_john;
GRANT disaster_coordinator TO coordinator_sarah;
GRANT disaster_viewer TO viewer_public;
GRANT rescue_volunteer TO volunteer_alex;

-- -----------------------------------------------------
-- REVOKE EXAMPLES
-- -----------------------------------------------------

-- Revoke specific privilege from a role
REVOKE DELETE ON Evacuation_Request FROM disaster_coordinator;

-- Revoke all privileges from a user
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM viewer_public;

-- Drop a role
-- DROP ROLE disaster_viewer;

-- -----------------------------------------------------
-- ROW LEVEL SECURITY (RLS)
-- Enable fine-grained access control
-- -----------------------------------------------------

-- Enable RLS on tables
ALTER TABLE Evacuation_Request ENABLE ROW LEVEL SECURITY;
ALTER TABLE Assignment ENABLE ROW LEVEL SECURITY;
ALTER TABLE Volunteer ENABLE ROW LEVEL SECURITY;

-- Policy: Coordinators can see all evacuation requests
CREATE POLICY coordinator_all_requests ON Evacuation_Request
    FOR ALL
    TO disaster_coordinator
    USING (true)
    WITH CHECK (true);

-- Policy: Volunteers can only see their own assignments
CREATE POLICY volunteer_own_assignments ON Assignment
    FOR SELECT
    TO rescue_volunteer
    USING (volunteer_id = current_setting('app.current_volunteer_id')::INTEGER);

-- Policy: Volunteers can only update their own status
CREATE POLICY volunteer_update_self ON Volunteer
    FOR UPDATE
    TO rescue_volunteer
    USING (volunteer_id = current_setting('app.current_volunteer_id')::INTEGER)
    WITH CHECK (volunteer_id = current_setting('app.current_volunteer_id')::INTEGER);

-- -----------------------------------------------------
-- AUDIT LOGGING
-- Track who changed what
-- -----------------------------------------------------

-- Create audit table
CREATE TABLE IF NOT EXISTS Data_Audit_Log (
    audit_id SERIAL PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    record_id INTEGER NOT NULL,
    operation VARCHAR(10) NOT NULL, -- INSERT, UPDATE, DELETE
    old_data JSONB,
    new_data JSONB,
    changed_by VARCHAR(100),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address INET
);

-- Grant access to audit table
GRANT SELECT, INSERT ON Data_Audit_Log TO disaster_admin;
GRANT USAGE, SELECT ON SEQUENCE data_audit_log_audit_id_seq TO disaster_admin;

-- Function to capture audit data
CREATE OR REPLACE FUNCTION audit_trigger_function()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO Data_Audit_Log (table_name, record_id, operation, new_data, changed_by)
        VALUES (TG_TABLE_NAME, NEW.request_id, TG_OP, row_to_json(NEW), current_user);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO Data_Audit_Log (table_name, record_id, operation, old_data, new_data, changed_by)
        VALUES (TG_TABLE_NAME, NEW.request_id, TG_OP, row_to_json(OLD), row_to_json(NEW), current_user);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO Data_Audit_Log (table_name, record_id, operation, old_data, changed_by)
        VALUES (TG_TABLE_NAME, OLD.request_id, TG_OP, row_to_json(OLD), current_user);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Attach audit trigger to critical tables
CREATE TRIGGER evacuation_request_audit
AFTER INSERT OR UPDATE OR DELETE ON Evacuation_Request
FOR EACH ROW
EXECUTE FUNCTION audit_trigger_function();

CREATE TRIGGER assignment_audit
AFTER INSERT OR UPDATE OR DELETE ON Assignment
FOR EACH ROW
EXECUTE FUNCTION audit_trigger_function();

-- =====================================================
-- CONCURRENCY CONTROL EXAMPLES
-- =====================================================

-- Set default isolation level for the session
SET SESSION CHARACTERISTICS AS TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- View current transaction isolation level
SHOW transaction_isolation;

-- Advisory Locks (Application-level locking)
-- Use when you need to lock resources not tied to specific rows

-- Acquire advisory lock (non-blocking)
SELECT pg_try_advisory_lock(100); -- Returns true if lock acquired, false otherwise

-- Acquire advisory lock (blocking, waits until available)
SELECT pg_advisory_lock(100);

-- Release advisory lock
SELECT pg_advisory_unlock(100);

-- Release all advisory locks held by current session
SELECT pg_advisory_unlock_all();

-- Example: Using advisory locks to prevent concurrent operations on same disaster
DO $$
BEGIN
    -- Try to acquire lock for disaster_id = 1
    IF pg_try_advisory_lock(100 + 1) THEN
        -- Safe to perform operations on disaster 1
        RAISE NOTICE 'Lock acquired for disaster 1';
        
        -- Perform operations...
        
        -- Release lock when done
        PERFORM pg_advisory_unlock(100 + 1);
    ELSE
        RAISE EXCEPTION 'Another user is processing disaster 1';
    END IF;
END $$;
