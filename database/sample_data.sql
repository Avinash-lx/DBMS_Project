-- =====================================================
-- DISASTER MANAGEMENT SYSTEM - SAMPLE DATA
-- =====================================================

-- =====================================================
-- 1. INSERT ADMINS
-- =====================================================
INSERT INTO Admin (username, password_hash, full_name, email, phone, role) VALUES
('admin1', 'hashed_password_123', 'John Smith', 'john@disaster-mgmt.org', '+1-555-0101', 'Manager'),
('admin2', 'hashed_password_456', 'Sarah Johnson', 'sarah@disaster-mgmt.org', '+1-555-0102', 'Supervisor'),
('admin3', 'hashed_password_789', 'Mike Chen', 'mike@disaster-mgmt.org', '+1-555-0103', 'Coordinator');

-- =====================================================
-- 2. INSERT DISASTERS
-- =====================================================
INSERT INTO Disaster (disaster_name, disaster_type, severity_level, location, latitude, longitude, description, start_date, status, created_by) VALUES
('Cyclone Vardah', 'Hurricane', 8, 'Coastal Region, Chennai', 13.0827, 80.2707, 'Category 3 cyclone with winds up to 125 mph', '2024-01-15 08:00:00', 'Active', 1),
('Chennai Building Fire', 'Fire', 6, 'T. Nagar Business District', 13.0418, 80.2341, 'Multi-building fire requiring evacuation', '2024-01-16 14:30:00', 'Active', 1),
('Adyar River Flood', 'Flood', 9, 'Adyar River Basin', 13.0012, 80.2565, 'Severe flooding affecting residential areas', '2024-01-14 06:00:00', 'Active', 2),
('Chennai Earthquake', 'Earthquake', 10, 'Chennai Metropolitan Area', 13.0827, 80.2707, 'Magnitude 6.2 earthquake with structural damage', '2024-01-10 03:45:00', 'Contained', 1);

-- =====================================================
-- 3. INSERT AFFECTED PERSONS
-- =====================================================
INSERT INTO Affected_Person (full_name, phone, email, id_proof_type, id_proof_number, current_location, latitude, longitude, special_needs, family_members_count) VALUES
('Rajesh Kumar', '+91-98765-43201', 'rajesh.k@email.com', 'Aadhaar', '123456789012', '123 Anna Salai, T. Nagar, Chennai', 13.0418, 80.2341, 'Wheelchair bound, diabetic', 3),
('Priya Sharma', '+91-98765-43202', 'priya.s@email.com', 'Aadhaar', '987654321098', '456 LB Road, Adyar, Chennai', 13.0012, 80.2565, 'Pregnant, 7 months', 2),
('Ramesh Iyer', '+91-98765-43203', 'ramesh.i@email.com', 'Aadhaar', '456789123456', '789 Gandhi Road, Mylapore, Chennai', 13.0368, 80.2676, 'Elderly, heart condition', 1),
('Lakshmi Nair', '+91-98765-43204', 'lakshmi.n@email.com', 'Aadhaar', '789123456789', '321 Cathedral Road, Alwarpet, Chennai', 13.0288, 80.2548, 'None', 4),
('Karthik Venkatesh', '+91-98765-43205', 'karthik.v@email.com', 'Aadhaar', '111222333444', '555 Velachery Main Road, Velachery, Chennai', 12.9819, 80.2185, 'Asthma, needs medication', 2),
('Anita Reddy', '+91-98765-43206', 'anita.r@email.com', 'Aadhaar', '222333444555', '777 OMR Road, Sholinganallur, Chennai', 12.8964, 80.2271, 'None', 1),
('Suresh Menon', '+91-98765-43207', 'suresh.m@email.com', 'Aadhaar', '333444555666', '999 ECR Road, Thiruvanmiyur, Chennai', 12.9830, 80.2594, 'Visual impairment', 3),
('Deepika Krishnan', '+91-98765-43208', 'deepika.k@email.com', 'Aadhaar', '444555666777', '111 Mount Road, Guindy, Chennai', 13.0067, 80.2206, 'Child with special needs', 5);

-- =====================================================
-- 4. INSERT VOLUNTEERS (Rescue Personnel)
-- =====================================================
INSERT INTO Volunteer (full_name, phone, email, skills, experience_years, current_location, availability) VALUES
('Arun Kumar', '+91-98765-52001', 'arun.k@rescue.org', ARRAY['Medical', 'Rescue'], 5, 'T. Nagar, Chennai', 'Available'),
('Meena Raghavan', '+91-98765-52002', 'meena.r@rescue.org', ARRAY['Transport', 'Food', 'Logistics'], 3, 'Adyar, Chennai', 'Available'),
('Vikram Rathore', '+91-98765-52003', 'vikram.r@rescue.org', ARRAY['Rescue', 'Medical', 'Transport'], 7, 'Mylapore, Chennai', 'Busy'),
('Sunita Devi', '+91-98765-52004', 'sunita.d@rescue.org', ARRAY['Medical', 'Counseling'], 4, 'Velachery, Chennai', 'Available'),
('Prakash Raj', '+91-98765-52005', 'prakash.r@rescue.org', ARRAY['Rescue', 'Technical'], 6, 'Anna Nagar, Chennai', 'Busy'),
('Kavitha Sundar', '+91-98765-52006', 'kavitha.s@rescue.org', ARRAY['Food', 'Water', 'Shelter'], 2, 'Thiruvanmiyur, Chennai', 'Available'),
('Mohan Das', '+91-98765-52007', 'mohan.d@rescue.org', ARRAY['Medical', 'Rescue', 'Transport'], 10, 'Nungambakkam, Chennai', 'Offline'),
('Radha Krishnan', '+91-98765-52008', 'radha.k@rescue.org', ARRAY['Medical', 'Child Care'], 8, 'Besant Nagar, Chennai', 'Available');

-- =====================================================
-- 5. INSERT RELIEF CENTERS
-- =====================================================
INSERT INTO Relief_Center (center_name, location, latitude, longitude, total_capacity, available_capacity, facilities, manager_name, contact_phone) VALUES
('Chennai Community Center', '500 Anna Salai, T. Nagar, Chennai', 13.0418, 80.2341, 500, 320, ARRAY['Food', 'Water', 'Medical', 'Power', 'Shelter'], 'Ramesh Kumar', '+91-44-2345-6781'),
('Chennai Trade Center', '900 GST Road, Guindy, Chennai', 13.0067, 80.2206, 1000, 750, ARRAY['Food', 'Water', 'Medical', 'Power', 'Shelter', 'Internet'], 'Lakshmi Venkatesh', '+91-44-2345-6782'),
('Anna University Emergency Shelter', '200 Sardar Patel Road, Guindy, Chennai', 13.0108, 80.2354, 300, 150, ARRAY['Food', 'Water', 'Medical', 'Power'], 'Suresh Menon', '+91-44-2345-6783'),
('Mylapore High School Gymnasium', '1000 Luz Church Road, Mylapore, Chennai', 13.0368, 80.2676, 200, 180, ARRAY['Food', 'Water', 'Shelter'], 'Deepika Nair', '+91-44-2345-6784'),
('Chepauk Sports Arena', '1500 Wallajah Road, Chepauk, Chennai', 13.0625, 80.2791, 800, 400, ARRAY['Food', 'Water', 'Medical', 'Power', 'Shelter', 'Internet'], 'Venkatesh Iyer', '+91-44-2345-6785');

-- =====================================================
-- 6. INSERT EVACUATION REQUESTS
-- =====================================================
INSERT INTO Evacuation_Request (person_id, disaster_id, request_date, priority_level, status, description) VALUES
(1, 1, '2024-01-15 09:30:00', 'High', 'Pending', 'Wheelchair bound, needs immediate evacuation'),
(2, 3, '2024-01-15 10:00:00', 'Critical', 'Assigned', 'Pregnant woman in flood zone'),
(3, 1, '2024-01-15 11:15:00', 'High', 'In Progress', 'Elderly man with heart condition'),
(4, 1, '2024-01-15 12:00:00', 'Medium', 'Pending', 'Family of 4 requesting evacuation'),
(5, 2, '2024-01-16 15:00:00', 'Critical', 'Assigned', 'Building fire evacuation needed'),
(6, 2, '2024-01-16 15:30:00', 'High', 'Pending', 'Smoke inhalation risk'),
(7, 3, '2024-01-15 08:45:00', 'High', 'In Progress', 'Visual impairment, flood rising'),
(8, 3, '2024-01-15 09:00:00', 'Medium', 'Completed', 'Family with special needs child - rescued');

-- =====================================================
-- 7. UPDATE REQUESTS WITH ASSIGNMENTS (Initial State)
-- =====================================================
UPDATE Evacuation_Request 
SET assigned_volunteer_id = 3, 
    assigned_center_id = 2, 
    assigned_by = 1, 
    assigned_at = '2024-01-15 10:15:00', 
    status = 'Assigned'
WHERE request_id = 2;

UPDATE Evacuation_Request 
SET assigned_volunteer_id = 3, 
    assigned_center_id = 1, 
    assigned_by = 1, 
    assigned_at = '2024-01-15 11:30:00', 
    status = 'In Progress'
WHERE request_id = 3;

UPDATE Evacuation_Request 
SET assigned_volunteer_id = 5, 
    assigned_center_id = 3, 
    assigned_by = 2, 
    assigned_at = '2024-01-16 15:15:00', 
    status = 'Assigned'
WHERE request_id = 5;

UPDATE Evacuation_Request 
SET assigned_volunteer_id = 6, 
    assigned_center_id = 2, 
    assigned_by = 2, 
    assigned_at = '2024-01-15 09:30:00', 
    assigned_at = '2024-01-15 11:00:00',
    completed_at = '2024-01-15 14:30:00',
    status = 'Completed'
WHERE request_id = 8;

-- Update volunteer status for assigned volunteers
UPDATE Volunteer SET availability = 'Busy' WHERE volunteer_id IN (3, 5, 6);

-- Update relief center capacities
UPDATE Relief_Center SET available_capacity = available_capacity - 1 WHERE center_id = 2; -- For request 2
UPDATE Relief_Center SET available_capacity = available_capacity - 1 WHERE center_id = 1; -- For request 3
UPDATE Relief_Center SET available_capacity = available_capacity - 1 WHERE center_id = 3; -- For request 5
UPDATE Relief_Center SET available_capacity = available_capacity - 5 WHERE center_id = 2; -- For request 8 (family of 5)

-- =====================================================
-- 8. INSERT ASSIGNMENT HISTORY
-- =====================================================
INSERT INTO Assignment (request_id, volunteer_id, center_id, admin_id, assigned_at, status) VALUES
(2, 3, 2, 1, '2024-01-15 10:15:00', 'Active'),
(3, 3, 1, 1, '2024-01-15 11:30:00', 'Active'),
(5, 5, 3, 2, '2024-01-16 15:15:00', 'Active'),
(8, 6, 2, 2, '2024-01-15 09:30:00', 'Completed');

COMMIT;
