-- =====================================================
-- DISASTER MANAGEMENT SYSTEM - QUERIES (DQL)
-- =====================================================

-- =====================================================
-- BASIC QUERIES
-- =====================================================

-- 1. Get All Available Volunteers
SELECT * FROM Available_Volunteers;

-- 2. Get All Pending Evacuation Requests with Details
SELECT * FROM Pending_Requests ORDER BY priority_level, request_date;

-- 3. Get Relief Center Status
SELECT * FROM Relief_Center_Status ORDER BY occupancy_percentage DESC;

-- 4. Get Current System Statistics
SELECT * FROM System_Statistics;

-- =====================================================
-- ADVANCED QUERIES WITH JOINS
-- =====================================================

-- 5. Get Complete Request Details with Person, Volunteer, and Center Info
SELECT 
    er.request_id,
    er.request_date,
    er.priority_level,
    er.status,
    ap.full_name AS affected_person,
    ap.phone AS person_contact,
    ap.current_location,
    ap.special_needs,
    v.full_name AS assigned_volunteer,
    v.phone AS volunteer_contact,
    rc.center_name AS relief_center,
    rc.location AS center_location,
    ad.full_name AS assigned_by_admin
FROM Evacuation_Request er
JOIN Affected_Person ap ON er.person_id = ap.person_id
LEFT JOIN Volunteer v ON er.assigned_volunteer_id = v.volunteer_id
LEFT JOIN Relief_Center rc ON er.assigned_center_id = rc.center_id
LEFT JOIN Admin ad ON er.assigned_by = ad.admin_id
ORDER BY 
    CASE er.priority_level 
        WHEN 'Critical' THEN 1 
        WHEN 'High' THEN 2 
        WHEN 'Medium' THEN 3 
        ELSE 4 
    END,
    er.request_date;

-- 6. Get All Active Assignments with Full Details
SELECT * FROM Active_Assignments_Dashboard;

-- 7. Get Volunteers by Skill
SELECT 
    volunteer_id,
    full_name,
    phone,
    skills,
    availability,
    experience_years
FROM Volunteer
WHERE skills @> ARRAY['Medical']::TEXT[]
    AND availability = 'Available'
    AND is_active = TRUE;

-- 8. Get Disaster Summary with Request Counts
SELECT 
    d.disaster_id,
    d.disaster_name,
    d.disaster_type,
    d.severity_level,
    d.location,
    d.status AS disaster_status,
    COUNT(er.request_id) AS total_requests,
    SUM(CASE WHEN er.status = 'Pending' THEN 1 ELSE 0 END) AS pending_count,
    SUM(CASE WHEN er.status IN ('Assigned', 'In Progress') THEN 1 ELSE 0 END) AS active_count,
    SUM(CASE WHEN er.status = 'Completed' THEN 1 ELSE 0 END) AS completed_count
FROM Disaster d
LEFT JOIN Evacuation_Request er ON d.disaster_id = er.disaster_id
GROUP BY d.disaster_id, d.disaster_name, d.disaster_type, d.severity_level, d.location, d.status
ORDER BY d.severity_level DESC;

-- 9. Get Volunteer Workload
SELECT 
    v.volunteer_id,
    v.full_name,
    v.availability,
    COUNT(a.assignment_id) AS active_assignments,
    v.total_assignments AS total_completed
FROM Volunteer v
LEFT JOIN Assignment a ON v.volunteer_id = a.volunteer_id AND a.status = 'Active'
GROUP BY v.volunteer_id, v.full_name, v.availability, v.total_assignments
ORDER BY active_assignments DESC, v.total_assignments DESC;

-- 10. Get Relief Centers Near Full Capacity (>80% occupancy)
SELECT 
    center_id,
    center_name,
    location,
    total_capacity,
    available_capacity,
    occupied_capacity,
    occupancy_percentage
FROM Relief_Center_Status
WHERE occupancy_percentage > 80
ORDER BY occupancy_percentage DESC;

-- =====================================================
-- SUBQUERIES
-- =====================================================

-- 11. Get Highest Priority Pending Request
SELECT * FROM Pending_Requests
WHERE priority_level = (SELECT MAX(priority_level) FROM Evacuation_Request WHERE status = 'Pending')
ORDER BY request_date
LIMIT 1;

-- 12. Get Relief Centers with Most Available Space
SELECT 
    center_id,
    center_name,
    available_capacity
FROM Relief_Center
WHERE available_capacity = (SELECT MAX(available_capacity) FROM Relief_Center WHERE is_operational = TRUE)
    AND is_operational = TRUE;

-- 13. Get Volunteers Who Have Never Been Assigned
SELECT 
    volunteer_id,
    full_name,
    phone,
    skills
FROM Volunteer
WHERE volunteer_id NOT IN (SELECT DISTINCT volunteer_id FROM Assignment)
    AND is_active = TRUE;

-- 14. Get Affected Persons with Multiple Requests (Repeat Requesters)
SELECT 
    ap.person_id,
    ap.full_name,
    ap.phone,
    COUNT(er.request_id) AS request_count
FROM Affected_Person ap
JOIN Evacuation_Request er ON ap.person_id = er.person_id
GROUP BY ap.person_id, ap.full_name, ap.phone
HAVING COUNT(er.request_id) > 1;

-- 15. Get Average Response Time by Priority
SELECT 
    priority_level,
    AVG(EXTRACT(EPOCH FROM (er.assigned_at - er.request_date))/60) AS avg_response_minutes,
    COUNT(*) AS request_count
FROM Evacuation_Request er
WHERE er.assigned_at IS NOT NULL
GROUP BY priority_level
ORDER BY 
    CASE priority_level 
        WHEN 'Critical' THEN 1 
        WHEN 'High' THEN 2 
        WHEN 'Medium' THEN 3 
        ELSE 4 
    END;

-- =====================================================
-- AGGREGATION QUERIES
-- =====================================================

-- 16. Daily Request Statistics
SELECT 
    DATE(request_date) AS date,
    COUNT(*) AS total_requests,
    SUM(CASE WHEN status = 'Pending' THEN 1 ELSE 0 END) AS pending,
    SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed
FROM Evacuation_Request
GROUP BY DATE(request_date)
ORDER BY date DESC;

-- 17. Facility Utilization Analysis
SELECT 
    unnest(facilities) AS facility,
    COUNT(*) AS center_count,
    SUM(total_capacity) AS total_capacity,
    SUM(total_capacity - available_capacity) AS total_occupied
FROM Relief_Center
WHERE is_operational = TRUE
GROUP BY unnest(facilities)
ORDER BY total_occupied DESC;

-- 18. Top Performing Volunteers (by completed assignments)
SELECT 
    v.volunteer_id,
    v.full_name,
    v.total_assignments,
    AVG(EXTRACT(EPOCH FROM (a.completed_at - a.assigned_at))/3600) AS avg_hours_per_assignment
FROM Volunteer v
LEFT JOIN Assignment a ON v.volunteer_id = a.volunteer_id AND a.status = 'Completed'
WHERE v.total_assignments > 0
GROUP BY v.volunteer_id, v.full_name, v.total_assignments
ORDER BY v.total_assignments DESC
LIMIT 10;
