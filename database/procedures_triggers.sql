-- =====================================================
-- DISASTER MANAGEMENT SYSTEM - PROCEDURES & TRIGGERS
-- =====================================================

-- =====================================================
-- PL/SQL PROCEDURES
-- =====================================================

-- 1. Procedure: Assign Volunteer to Request (Complete Transaction)
-- This procedure handles the entire assignment process atomically
CREATE OR REPLACE PROCEDURE assign_volunteer_to_request(
    p_request_id INTEGER,
    p_volunteer_id INTEGER,
    p_center_id INTEGER,
    p_admin_id INTEGER,
    OUT p_status TEXT,
    OUT p_message TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_volunteer_available VARCHAR(20);
    v_center_capacity INTEGER;
    v_request_status VARCHAR(20);
BEGIN
    -- Initialize output
    p_status := 'ERROR';
    p_message := '';
    
    -- Check if request exists and is pending
    SELECT status INTO v_request_status
    FROM Evacuation_Request
    WHERE request_id = p_request_id;
    
    IF v_request_status IS NULL THEN
        p_message := 'Request not found';
        RETURN;
    END IF;
    
    IF v_request_status != 'Pending' THEN
        p_message := 'Request is already ' || v_request_status;
        RETURN;
    END IF;
    
    -- Check volunteer availability
    SELECT availability INTO v_volunteer_available
    FROM Volunteer
    WHERE volunteer_id = p_volunteer_id;
    
    IF v_volunteer_available IS NULL THEN
        p_message := 'Volunteer not found';
        RETURN;
    END IF;
    
    IF v_volunteer_available != 'Available' THEN
        p_message := 'Volunteer is not available (currently: ' || v_volunteer_available || ')';
        RETURN;
    END IF;
    
    -- Check relief center capacity
    SELECT available_capacity INTO v_center_capacity
    FROM Relief_Center
    WHERE center_id = p_center_id;
    
    IF v_center_capacity IS NULL THEN
        p_message := 'Relief center not found';
        RETURN;
    END IF;
    
    IF v_center_capacity <= 0 THEN
        p_message := 'Relief center is at full capacity';
        RETURN;
    END IF;
    
    -- All checks passed, perform assignment
    -- Step 1: Update evacuation request
    UPDATE Evacuation_Request
    SET 
        assigned_volunteer_id = p_volunteer_id,
        assigned_center_id = p_center_id,
        assigned_by = p_admin_id,
        assigned_at = CURRENT_TIMESTAMP,
        status = 'Assigned'
    WHERE request_id = p_request_id;
    
    -- Step 2: Update volunteer status
    UPDATE Volunteer
    SET 
        availability = 'Busy',
        total_assignments = total_assignments + 1
    WHERE volunteer_id = p_volunteer_id;
    
    -- Step 3: Update relief center capacity
    UPDATE Relief_Center
    SET available_capacity = available_capacity - 1
    WHERE center_id = p_center_id;
    
    -- Step 4: Create assignment record
    INSERT INTO Assignment (request_id, volunteer_id, center_id, admin_id, assigned_at, status)
    VALUES (p_request_id, p_volunteer_id, p_center_id, p_admin_id, CURRENT_TIMESTAMP, 'Active');
    
    p_status := 'SUCCESS';
    p_message := 'Volunteer assigned successfully';
    
EXCEPTION
    WHEN OTHERS THEN
        p_status := 'ERROR';
        p_message := 'Database error: ' || SQLERRM;
        RAISE;
END;
$$;

-- 2. Procedure: Complete Evacuation Request
CREATE OR REPLACE PROCEDURE complete_evacuation_request(
    p_request_id INTEGER,
    p_notes TEXT DEFAULT NULL,
    OUT p_status TEXT,
    OUT p_message TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_volunteer_id INTEGER;
    v_center_id INTEGER;
    v_family_count INTEGER;
BEGIN
    -- Initialize output
    p_status := 'ERROR';
    p_message := '';
    
    -- Get current assignment details
    SELECT 
        assigned_volunteer_id, 
        assigned_center_id,
        family_members_count
    INTO 
        v_volunteer_id, 
        v_center_id,
        v_family_count
    FROM Evacuation_Request er
    JOIN Affected_Person ap ON er.person_id = ap.person_id
    WHERE request_id = p_request_id;
    
    IF v_volunteer_id IS NULL THEN
        p_message := 'No volunteer assigned to this request';
        RETURN;
    END IF;
    
    -- Update request status
    UPDATE Evacuation_Request
    SET 
        status = 'Completed',
        completed_at = CURRENT_TIMESTAMP,
        notes = COALESCE(notes || '; ' || p_notes, p_notes)
    WHERE request_id = p_request_id;
    
    -- Free up volunteer
    UPDATE Volunteer
    SET availability = 'Available'
    WHERE volunteer_id = v_volunteer_id;
    
    -- Update assignment record
    UPDATE Assignment
    SET 
        status = 'Completed',
        completed_at = CURRENT_TIMESTAMP
    WHERE request_id = p_request_id AND status = 'Active';
    
    p_status := 'SUCCESS';
    p_message := 'Request completed successfully';
    
EXCEPTION
    WHEN OTHERS THEN
        p_status := 'ERROR';
        p_message := 'Database error: ' || SQLERRM;
        RAISE;
END;
$$;

-- 3. Procedure: Cancel Assignment
CREATE OR REPLACE PROCEDURE cancel_assignment(
    p_request_id INTEGER,
    p_reason TEXT,
    OUT p_status TEXT,
    OUT p_message TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_volunteer_id INTEGER;
    v_center_id INTEGER;
BEGIN
    -- Initialize output
    p_status := 'ERROR';
    p_message := '';
    
    -- Get current assignment
    SELECT assigned_volunteer_id, assigned_center_id
    INTO v_volunteer_id, v_center_id
    FROM Evacuation_Request
    WHERE request_id = p_request_id;
    
    IF v_volunteer_id IS NULL THEN
        p_message := 'No active assignment found';
        RETURN;
    END IF;
    
    -- Update request
    UPDATE Evacuation_Request
    SET 
        status = 'Cancelled',
        notes = COALESCE(notes || '; Cancelled: ' || p_reason, 'Cancelled: ' || p_reason),
        assigned_volunteer_id = NULL,
        assigned_center_id = NULL
    WHERE request_id = p_request_id;
    
    -- Free volunteer
    UPDATE Volunteer
    SET availability = 'Available'
    WHERE volunteer_id = v_volunteer_id;
    
    -- Restore center capacity
    UPDATE Relief_Center
    SET available_capacity = available_capacity + 1
    WHERE center_id = v_center_id;
    
    -- Update assignment
    UPDATE Assignment
    SET 
        status = 'Cancelled',
        notes = p_reason
    WHERE request_id = p_request_id AND status = 'Active';
    
    p_status := 'SUCCESS';
    p_message := 'Assignment cancelled successfully';
    
EXCEPTION
    WHEN OTHERS THEN
        p_status := 'ERROR';
        p_message := 'Database error: ' || SQLERRM;
        RAISE;
END;
$$;

-- 4. Procedure: Get Dashboard Statistics
CREATE OR REPLACE PROCEDURE get_dashboard_statistics(
    OUT critical_pending INTEGER,
    OUT high_pending INTEGER,
    OUT available_volunteers INTEGER,
    OUT active_rescues INTEGER,
    OUT near_full_centers INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Count critical priority pending requests
    SELECT COUNT(*) INTO critical_pending
    FROM Evacuation_Request
    WHERE status = 'Pending' AND priority_level = 'Critical';
    
    -- Count high priority pending requests
    SELECT COUNT(*) INTO high_pending
    FROM Evacuation_Request
    WHERE status = 'Pending' AND priority_level = 'High';
    
    -- Count available volunteers
    SELECT COUNT(*) INTO available_volunteers
    FROM Volunteer
    WHERE availability = 'Available' AND is_active = TRUE;
    
    -- Count active rescues
    SELECT COUNT(*) INTO active_rescues
    FROM Evacuation_Request
    WHERE status IN ('Assigned', 'In Progress');
    
    -- Count centers near full capacity (>80%)
    SELECT COUNT(*) INTO near_full_centers
    FROM Relief_Center
    WHERE is_operational = TRUE
    AND ((total_capacity - available_capacity)::NUMERIC / total_capacity) > 0.80;
END;
$$;

-- =====================================================
-- TRIGGERS
-- =====================================================

-- 1. Trigger: Log Assignment Changes
-- Creates an audit trail whenever assignments are modified
CREATE TABLE IF NOT EXISTS Assignment_Log (
    log_id SERIAL PRIMARY KEY,
    request_id INTEGER,
    volunteer_id INTEGER,
    center_id INTEGER,
    action VARCHAR(20) NOT NULL, -- 'CREATED', 'COMPLETED', 'CANCELLED'
    performed_by INTEGER,
    performed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    notes TEXT
);

-- Trigger function for logging
CREATE OR REPLACE FUNCTION log_assignment_change()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO Assignment_Log (request_id, volunteer_id, center_id, action, new_status, performed_at)
        VALUES (NEW.request_id, NEW.volunteer_id, NEW.center_id, 'CREATED', NEW.status, CURRENT_TIMESTAMP);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.status != OLD.status THEN
            INSERT INTO Assignment_Log (request_id, volunteer_id, center_id, action, old_status, new_status, performed_at)
            VALUES (NEW.request_id, NEW.volunteer_id, NEW.center_id, 
                    CASE NEW.status 
                        WHEN 'Completed' THEN 'COMPLETED' 
                        WHEN 'Cancelled' THEN 'CANCELLED' 
                        ELSE 'UPDATED' 
                    END,
                    OLD.status, NEW.status, CURRENT_TIMESTAMP);
        END IF;
        RETURN NEW;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Attach trigger to Assignment table
DROP TRIGGER IF EXISTS assignment_log_trigger ON Assignment;
CREATE TRIGGER assignment_log_trigger
AFTER INSERT OR UPDATE ON Assignment
FOR EACH ROW
EXECUTE FUNCTION log_assignment_change();

-- 2. Trigger: Auto-update Volunteer Status on Assignment
-- Updates volunteer availability when they are assigned
CREATE OR REPLACE FUNCTION update_volunteer_on_assignment()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'Active' THEN
        UPDATE Volunteer 
        SET availability = 'Busy' 
        WHERE volunteer_id = NEW.volunteer_id;
    ELSIF NEW.status IN ('Completed', 'Cancelled') THEN
        UPDATE Volunteer 
        SET availability = 'Available' 
        WHERE volunteer_id = NEW.volunteer_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS volunteer_status_trigger ON Assignment;
CREATE TRIGGER volunteer_status_trigger
AFTER INSERT OR UPDATE ON Assignment
FOR EACH ROW
EXECUTE FUNCTION update_volunteer_on_assignment();

-- 3. Trigger: Prevent Over-capacity Relief Center
CREATE OR REPLACE FUNCTION check_center_capacity()
RETURNS TRIGGER AS $$
DECLARE
    v_current_capacity INTEGER;
BEGIN
    IF NEW.center_id IS NOT NULL AND NEW.assigned_center_id != OLD.assigned_center_id THEN
        SELECT available_capacity INTO v_current_capacity
        FROM Relief_Center
        WHERE center_id = NEW.center_id;
        
        IF v_current_capacity <= 0 THEN
            RAISE EXCEPTION 'Relief center % is at full capacity', NEW.center_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS center_capacity_trigger ON Evacuation_Request;
CREATE TRIGGER center_capacity_trigger
BEFORE UPDATE ON Evacuation_Request
FOR EACH ROW
WHEN (OLD.assigned_center_id IS DISTINCT FROM NEW.assigned_center_id)
EXECUTE FUNCTION check_center_capacity();

-- 4. Trigger: Update Relief Center Occupancy on Assignment
CREATE OR REPLACE FUNCTION update_center_occupancy()
RETURNS TRIGGER AS $$
BEGIN
    -- If new assignment is created
    IF TG_OP = 'INSERT' AND NEW.status = 'Active' THEN
        UPDATE Relief_Center 
        SET available_capacity = GREATEST(0, available_capacity - 1)
        WHERE center_id = NEW.center_id;
    -- If assignment is completed or cancelled
    ELSIF TG_OP = 'UPDATE' AND OLD.status = 'Active' AND NEW.status IN ('Completed', 'Cancelled') THEN
        UPDATE Relief_Center 
        SET available_capacity = LEAST(total_capacity, available_capacity + 1)
        WHERE center_id = NEW.center_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS center_occupancy_trigger ON Assignment;
CREATE TRIGGER center_occupancy_trigger
AFTER INSERT OR UPDATE ON Assignment
FOR EACH ROW
EXECUTE FUNCTION update_center_occupancy();

-- 5. Trigger: Set Request Status on Assignment
CREATE OR REPLACE FUNCTION sync_request_status()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE Evacuation_Request 
        SET status = 'Assigned', assigned_at = NEW.assigned_at
        WHERE request_id = NEW.request_id;
    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.status = 'Completed' THEN
            UPDATE Evacuation_Request 
            SET status = 'Completed', completed_at = NEW.completed_at
            WHERE request_id = NEW.request_id;
        ELSIF NEW.status = 'Cancelled' THEN
            UPDATE Evacuation_Request 
            SET status = 'Pending', assigned_volunteer_id = NULL, assigned_center_id = NULL
            WHERE request_id = NEW.request_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS request_status_sync_trigger ON Assignment;
CREATE TRIGGER request_status_sync_trigger
AFTER INSERT OR UPDATE ON Assignment
FOR EACH ROW
EXECUTE FUNCTION sync_request_status();

-- =====================================================
-- FUNCTIONS
-- =====================================================

-- Function: Get Nearest Relief Center
CREATE OR REPLACE FUNCTION get_nearest_relief_center(
    p_latitude DECIMAL(10, 8),
    p_longitude DECIMAL(11, 8)
)
RETURNS TABLE (
    center_id INTEGER,
    center_name VARCHAR(100),
    distance_km DECIMAL(10, 2),
    available_capacity INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        rc.center_id,
        rc.center_name,
        ROUND(
            6371 * acos(
                cos(radians(p_latitude)) * cos(radians(rc.latitude)) *
                cos(radians(rc.longitude) - radians(p_longitude)) +
                sin(radians(p_latitude)) * sin(radians(rc.latitude))
            )::NUMERIC, 2
        ) AS distance_km,
        rc.available_capacity
    FROM Relief_Center rc
    WHERE rc.is_operational = TRUE
        AND rc.available_capacity > 0
    ORDER BY distance_km
    LIMIT 5;
END;
$$ LANGUAGE plpgsql;

-- Function: Get Volunteer Workload Report
CREATE OR REPLACE FUNCTION get_volunteer_workload(
    p_volunteer_id INTEGER
)
RETURNS TABLE (
    assignment_id INTEGER,
    affected_person_name VARCHAR(100),
    affected_person_phone VARCHAR(20),
    location VARCHAR(200),
    priority_level VARCHAR(20),
    assigned_at TIMESTAMP,
    hours_active DECIMAL(5, 2)
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        a.assignment_id,
        ap.full_name AS affected_person_name,
        ap.phone AS affected_person_phone,
        ap.current_location AS location,
        er.priority_level,
        a.assigned_at,
        ROUND(EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - a.assigned_at))/3600, 2) AS hours_active
    FROM Assignment a
    JOIN Evacuation_Request er ON a.request_id = er.request_id
    JOIN Affected_Person ap ON er.person_id = ap.person_id
    WHERE a.volunteer_id = p_volunteer_id
        AND a.status = 'Active'
    ORDER BY a.assigned_at;
END;
$$ LANGUAGE plpgsql;
