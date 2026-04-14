# 🆘 Disaster Management System

A comprehensive database-driven disaster management system with transaction-safe operations, concurrency control, and an admin dashboard for coordinating rescue operations.

## 📋 System Overview

The system manages disaster response coordination between:
- **Administrators** - Monitor situations and manage assignments
- **Volunteers (Rescue Personnel)** - Execute evacuations
- **Affected People** - Request evacuation assistance
- **Relief Centers** - Provide shelter and resources

## 🗂️ Project Structure

```
disaster-management/
├── database/
│   ├── schema.sql              # DDL - Database schema (3NF normalized)
│   ├── sample_data.sql         # DML - Sample data insertion
│   ├── queries.sql             # DQL - Complex queries with joins
│   ├── procedures_triggers.sql # PL/SQL - Procedures and triggers
│   └── transactions_security.sql # TCL & DCL - Transactions and security
├── admin-dashboard/
│   ├── index.html              # Admin dashboard UI
│   ├── login.html              # Admin login page
│   └── app.js                  # Dashboard JavaScript logic
└── README.md                   # This file
```

## 🔐 Authentication

The admin dashboard includes a secure login system:

- **Login Page:** `login.html`
- **Session Management:** Uses localStorage to maintain login state
- **Auto-redirect:** Unauthenticated users are redirected to login
- **Logout:** Available from dashboard header

### Demo Credentials
```
Username: admin
Password: admin123
```

> ⚠️ **Note:** This is a frontend-only demo. In production, implement proper backend authentication with:
> - Password hashing (bcrypt)
> - JWT tokens or session cookies
> - HTTPS encryption
> - Rate limiting for login attempts

## 🎯 Key Features

### Database Features
- ✅ **3NF Normalized Schema** - No redundancy, data integrity maintained
- ✅ **ACID Transactions** - All critical operations are atomic
- ✅ **Concurrency Control** - SERIALIZABLE isolation + row-level locking
- ✅ **Stored Procedures** - `assign_volunteer_to_request`, `complete_evacuation_request`
- ✅ **Triggers** - Auto-update volunteer status, center capacity, audit logging
- ✅ **Views** - Available volunteers, pending requests, relief center status
- ✅ **Access Control** - Role-based permissions (Admin, Coordinator, Volunteer, Viewer)

### Admin Dashboard Features
- ✅ **Real-time Statistics** - Critical requests, active rescues, available resources
- ✅ **Request Management** - Create, assign, track evacuation requests
- ✅ **Volunteer Management** - View availability, toggle status
- ✅ **Relief Center Monitoring** - Capacity tracking, occupancy visualization
- ✅ **Quick Actions** - Auto-assign volunteers, complete evacuations

## 🚀 Quick Start

### 1. Database Setup (PostgreSQL)

```bash
# Create database
createdb disaster_management

# Run schema
psql -d disaster_management -f database/schema.sql

# Insert sample data
psql -d disaster_management -f database/sample_data.sql

# Create procedures and triggers
psql -d disaster_management -f database/procedures_triggers.sql

# Set up security (optional)
psql -d disaster_management -f database/transactions_security.sql
```

### 2. Launch Admin Dashboard

```bash
# Navigate to dashboard
cd admin-dashboard

# Serve with any static server
python3 -m http.server 8080
# or
npx serve .
```

**Access the Application:**
1. Open http://localhost:8080 in browser
2. You'll be redirected to the **Login Page**
3. Use demo credentials:
   - **Username:** `admin`
   - **Password:** `admin123`
4. After login, access the dashboard

## 📊 Database Schema (3NF)

### Core Tables

| Table | Purpose | Key Fields |
|-------|---------|------------|
| `Admin` | System administrators | admin_id, username, role |
| `Disaster` | Disaster events | disaster_id, type, severity, location |
| `Affected_Person` | People needing help | person_id, name, location, special_needs |
| `Volunteer` | Rescue personnel | volunteer_id, skills, availability |
| `Relief_Center` | Evacuation centers | center_id, capacity, facilities |
| `Evacuation_Request` | Help requests | request_id, priority, status, assignments |
| `Assignment` | Assignment history | assignment_id, request, volunteer, center |

### Entity Relationships

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────┐
│   Admin     │────▶│ Evacuation_Request │◀────│ Affected_Person│
└─────────────┘     └──────────────────┘     └─────────────┘
                            │
                            │
              ┌─────────────┼─────────────┐
              ▼             ▼             ▼
        ┌─────────┐   ┌──────────┐   ┌──────────────┐
        │Volunteer│   │Disaster  │   │Relief_Center │
        └─────────┘   └──────────┘   └──────────────┘
              │                           ▲
              └───────────┬───────────────┘
                          │
                    ┌─────────────┐
                    │ Assignment  │
                    └─────────────┘
```

## ⚙️ ACID Transaction Example

```sql
-- Assign volunteer with full ACID guarantees
START TRANSACTION;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- Step 1: Create assignment record
INSERT INTO Assignment (request_id, volunteer_id, center_id, admin_id, status)
VALUES (1, 101, 201, 1, 'Active');

-- Step 2: Update volunteer status
UPDATE Volunteer SET availability = 'Busy' WHERE volunteer_id = 101;

-- Step 3: Decrease center capacity
UPDATE Relief_Center SET available_capacity = available_capacity - 1 WHERE center_id = 201;

-- Step 4: Update request status
UPDATE Evacuation_Request SET status = 'Assigned' WHERE request_id = 1;

COMMIT;
-- If any step fails, entire transaction rolls back
```

## 🔒 Security & Access Control

### Roles

| Role | Permissions |
|------|-------------|
| `disaster_admin` | Full access to all tables and procedures |
| `disaster_coordinator` | Manage requests, assignments, view all data |
| `disaster_viewer` | Read-only access to all data |
| `rescue_volunteer` | View own assignments, update own status |

### Example User Creation

```sql
-- Create users
CREATE USER admin_john WITH PASSWORD 'secure_pass';
CREATE USER coordinator_sarah WITH PASSWORD 'secure_pass';

-- Assign roles
GRANT disaster_admin TO admin_john;
GRANT disaster_coordinator TO coordinator_sarah;
```

## 🔄 Concurrency Control

### Problem Prevention

| Problem | Solution | Implementation |
|---------|----------|----------------|
| **Dirty Read** | Isolation Level | `SET TRANSACTION ISOLATION LEVEL SERIALIZABLE` |
| **Lost Update** | Row-Level Locking | `SELECT ... FOR UPDATE` |
| **Double Assignment** | Advisory Locks | `pg_advisory_lock(center_id)` |

### Example: Preventing Double Assignment

```sql
-- Two admins try to assign the same volunteer
-- Transaction A:
BEGIN;
SELECT * FROM Volunteer WHERE volunteer_id = 101 FOR UPDATE;
-- (Acquires lock, blocks Transaction B)
UPDATE Volunteer SET availability = 'Busy' WHERE volunteer_id = 101;
COMMIT;
-- (Lock released, Transaction B proceeds and sees 'Busy')
```

## 📈 Key Queries

### Available Volunteers
```sql
SELECT * FROM Available_Volunteers;
```

### Pending Critical Requests
```sql
SELECT * FROM Pending_Requests 
WHERE priority_level = 'Critical' 
ORDER BY request_date;
```

### Relief Center Status
```sql
SELECT * FROM Relief_Center_Status;
```

### Active Assignments Dashboard
```sql
SELECT * FROM Active_Assignments_Dashboard;
```

## 🧪 Testing Transactions

### Test Rollback
```sql
START TRANSACTION;
UPDATE Relief_Center SET available_capacity = available_capacity - 100 WHERE center_id = 1;
-- Oops, that would make it negative!
ROLLBACK;  -- Changes undone
```

### Test Concurrent Access
Open two psql sessions:

**Session 1:**
```sql
BEGIN;
SELECT * FROM Volunteer WHERE volunteer_id = 1 FOR UPDATE;
-- Wait 10 seconds...
UPDATE Volunteer SET availability = 'Busy' WHERE volunteer_id = 1;
COMMIT;
```

**Session 2:** (run while Session 1 holding lock)
```sql
BEGIN;
SELECT * FROM Volunteer WHERE volunteer_id = 1 FOR UPDATE;
-- This will wait until Session 1 commits
```

## 📱 Dashboard Usage

### Main Dashboard
- View real-time statistics (critical requests, active rescues, available resources)
- Quick actions: Create request, Assign volunteer

### Evacuation Requests
- View all requests with filter options
- See priority levels, status, assigned volunteer/center
- Quick assign button for pending requests

### Volunteers
- View all rescue personnel with skills and availability
- Toggle volunteer status (Available/Busy)
- Track total assignments

### Relief Centers
- Monitor capacity with visual progress bars
- See occupancy percentage
- Identify centers near full capacity (>80%)

### Assignments
- Track active rescues
- Monitor hours active
- Complete evacuations

## 🔧 Technologies Used

- **PostgreSQL** - Relational database with ACID support
- **SQL** - Data definition, manipulation, and control
- **PL/pgSQL** - Stored procedures and triggers
- **HTML5/CSS3** - Dashboard interface
- **JavaScript** - Dashboard interactivity

## 📚 Documentation Files

| File | Description |
|------|-------------|
| `schema.sql` | Complete database schema with constraints, indexes, and views |
| `sample_data.sql` | Realistic test data for all tables |
| `queries.sql` | 18+ analytical queries with joins and aggregations |
| `procedures_triggers.sql` | Stored procedures, functions, and triggers |
| `transactions_security.sql` | Transaction examples, TCL, and DCL security setup |
| `index.html` | Admin dashboard user interface |
| `app.js` | Dashboard JavaScript with mock API |

## ✅ Expected Outcomes

1. **Data Consistency** - ACID transactions ensure no orphaned records
2. **Concurrent Safety** - Multiple admins can work simultaneously without conflicts
3. **Audit Trail** - All assignments logged for accountability
4. **Real-time Monitoring** - Live dashboard shows current situation
5. **Role-based Security** - Users only access appropriate data

## 🎓 Learning Outcomes

Through this project, you'll learn:
- Database normalization (3NF)
- Transaction management (ACID properties)
- Concurrency control (isolation levels, locking)
- Stored procedures and triggers
- Role-based access control (RBAC)
- Complex SQL queries with joins
- Database security best practices

## 📧 Contact & Support

For issues or questions about the database design or implementation.

---

**Created for:** Database Management Systems Course  
**Technologies:** PostgreSQL, SQL, PL/pgSQL, HTML, JavaScript
