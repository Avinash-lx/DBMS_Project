// =====================================================
// DISASTER MANAGEMENT SYSTEM - ADMIN DASHBOARD JS
// =====================================================

// Mock Data (Replace with actual API calls)
const mockData = {
    requests: [
        { id: 1, person: { name: 'Rajesh Kumar', phone: '+91-98765-43201', location: '123 Anna Salai, T. Nagar, Chennai', specialNeeds: 'Wheelchair bound' }, priority: 'High', disaster: 'Cyclone Vardah', status: 'Pending', volunteer: null, center: null },
        { id: 2, person: { name: 'Priya Sharma', phone: '+91-98765-43202', location: '456 LB Road, Adyar, Chennai', specialNeeds: 'Pregnant, 7 months' }, priority: 'Critical', disaster: 'Adyar River Flood', status: 'Assigned', volunteer: 'Vikram Rathore', center: 'Chennai Trade Center' },
        { id: 3, person: { name: 'Ramesh Iyer', phone: '+91-98765-43203', location: '789 Gandhi Road, Mylapore, Chennai', specialNeeds: 'Elderly, heart condition' }, priority: 'High', disaster: 'Cyclone Vardah', status: 'In Progress', volunteer: 'Vikram Rathore', center: 'Chennai Community Center' },
        { id: 4, person: { name: 'Lakshmi Nair', phone: '+91-98765-43204', location: '321 Cathedral Road, Alwarpet, Chennai', specialNeeds: 'None' }, priority: 'Medium', disaster: 'Cyclone Vardah', status: 'Pending', volunteer: null, center: null },
        { id: 5, person: { name: 'Karthik Venkatesh', phone: '+91-98765-43205', location: '555 Velachery Main Road, Velachery, Chennai', specialNeeds: 'Asthma' }, priority: 'Critical', disaster: 'Chennai Building Fire', status: 'Assigned', volunteer: 'Prakash Raj', center: 'Anna University Emergency Shelter' },
        { id: 6, person: { name: 'Anita Reddy', phone: '+91-98765-43206', location: '777 OMR Road, Sholinganallur, Chennai', specialNeeds: 'None' }, priority: 'High', disaster: 'Chennai Building Fire', status: 'Pending', volunteer: null, center: null },
        { id: 7, person: { name: 'Suresh Menon', phone: '+91-98765-43207', location: '999 ECR Road, Thiruvanmiyur, Chennai', specialNeeds: 'Visual impairment' }, priority: 'High', disaster: 'Adyar River Flood', status: 'In Progress', volunteer: 'Meena Raghavan', center: 'Chepauk Sports Arena' },
        { id: 8, person: { name: 'Deepika Krishnan', phone: '+91-98765-43208', location: '111 Mount Road, Guindy, Chennai', specialNeeds: 'Child with special needs' }, priority: 'Medium', disaster: 'Adyar River Flood', status: 'Completed', volunteer: 'Kavitha Sundar', center: 'Chennai Trade Center' }
    ],
    volunteers: [
        { id: 1, name: 'Arun Kumar', phone: '+91-98765-52001', skills: ['Medical', 'Rescue'], experience: 5, status: 'Available', totalAssignments: 12 },
        { id: 2, name: 'Meena Raghavan', phone: '+91-98765-52002', skills: ['Transport', 'Food', 'Logistics'], experience: 3, status: 'Busy', totalAssignments: 8 },
        { id: 3, name: 'Vikram Rathore', phone: '+91-98765-52003', skills: ['Rescue', 'Medical', 'Transport'], experience: 7, status: 'Busy', totalAssignments: 25 },
        { id: 4, name: 'Sunita Devi', phone: '+91-98765-52004', skills: ['Medical', 'Counseling'], experience: 4, status: 'Available', totalAssignments: 15 },
        { id: 5, name: 'Prakash Raj', phone: '+91-98765-52005', skills: ['Rescue', 'Technical'], experience: 6, status: 'Busy', totalAssignments: 20 },
        { id: 6, name: 'Kavitha Sundar', phone: '+91-98765-52006', skills: ['Food', 'Water', 'Shelter'], experience: 2, status: 'Available', totalAssignments: 5 },
        { id: 7, name: 'Mohan Das', phone: '+91-98765-52007', skills: ['Medical', 'Rescue', 'Transport'], experience: 10, status: 'Offline', totalAssignments: 45 },
        { id: 8, name: 'Radha Krishnan', phone: '+91-98765-52008', skills: ['Medical', 'Child Care'], experience: 8, status: 'Available', totalAssignments: 30 }
    ],
    centers: [
        { id: 1, name: 'Chennai Community Center', location: '500 Anna Salai, T. Nagar, Chennai', totalCapacity: 500, availableCapacity: 320, facilities: ['Food', 'Water', 'Medical', 'Power', 'Shelter'], operational: true },
        { id: 2, name: 'Chennai Trade Center', location: '900 GST Road, Guindy, Chennai', totalCapacity: 1000, availableCapacity: 750, facilities: ['Food', 'Water', 'Medical', 'Power', 'Shelter', 'Internet'], operational: true },
        { id: 3, name: 'Anna University Emergency Shelter', location: '200 Sardar Patel Road, Guindy, Chennai', totalCapacity: 300, availableCapacity: 150, facilities: ['Food', 'Water', 'Medical', 'Power'], operational: true },
        { id: 4, name: 'Mylapore High School Gymnasium', location: '1000 Luz Church Road, Mylapore, Chennai', totalCapacity: 200, availableCapacity: 180, facilities: ['Food', 'Water', 'Shelter'], operational: true },
        { id: 5, name: 'Chepauk Sports Arena', location: '1500 Wallajah Road, Chepauk, Chennai', totalCapacity: 800, availableCapacity: 400, facilities: ['Food', 'Water', 'Medical', 'Power', 'Shelter', 'Internet'], operational: true }
    ],
    assignments: [
        { id: 1, volunteer: 'Vikram Rathore', person: 'Priya Sharma', location: '456 LB Road, Adyar, Chennai', center: 'Chennai Trade Center', priority: 'Critical', assignedAt: '2024-01-15 10:15:00', hoursActive: 2.5 },
        { id: 2, volunteer: 'Vikram Rathore', person: 'Ramesh Iyer', location: '789 Gandhi Road, Mylapore, Chennai', center: 'Chennai Community Center', priority: 'High', assignedAt: '2024-01-15 11:30:00', hoursActive: 1.25 },
        { id: 3, volunteer: 'Prakash Raj', person: 'Karthik Venkatesh', location: '555 Velachery Main Road, Velachery, Chennai', center: 'Anna University Emergency Shelter', priority: 'Critical', assignedAt: '2024-01-16 15:15:00', hoursActive: 0.5 },
        { id: 4, volunteer: 'Meena Raghavan', person: 'Suresh Menon', location: '999 ECR Road, Thiruvanmiyur, Chennai', center: 'Chepauk Sports Arena', priority: 'High', assignedAt: '2024-01-15 09:30:00', hoursActive: 3.0 }
    ]
};

// State management
let currentTab = 'dashboard';
let selectedRequestId = null;

// Initialize
document.addEventListener('DOMContentLoaded', () => {
    // Display logged in username
    const username = localStorage.getItem('adminUsername') || 'Admin';
    const usernameEl = document.getElementById('admin-username');
    if (usernameEl) usernameEl.textContent = username;
    
    initializeTabs();
    initializeRippleEffects();
    initializeButtonEffects();
    loadDashboard();
    loadAllTables();
    setInterval(refreshData, 30000); // Auto-refresh every 30 seconds
});

// Logout function
function logout() {
    // Clear login data
    localStorage.removeItem('adminLoggedIn');
    localStorage.removeItem('adminUsername');
    localStorage.removeItem('loginTime');
    
    // Show toast
    showToast('👋 Logged out successfully', 'info');
    
    // Redirect to login page after short delay
    setTimeout(() => {
        window.location.href = 'login.html';
    }, 500);
}

// Ripple Effect for Buttons
function initializeRippleEffects() {
    document.querySelectorAll('.btn').forEach(button => {
        button.addEventListener('click', function(e) {
            const rect = button.getBoundingClientRect();
            const x = e.clientX - rect.left;
            const y = e.clientY - rect.top;
            
            const ripple = document.createElement('span');
            ripple.classList.add('ripple');
            ripple.style.left = x + 'px';
            ripple.style.top = y + 'px';
            
            button.appendChild(ripple);
            
            setTimeout(() => ripple.remove(), 600);
        });
    });
}

// Button Loading States
function setButtonLoading(button, loading = true) {
    if (loading) {
        button.classList.add('btn-loading');
        button.dataset.originalText = button.textContent;
    } else {
        button.classList.remove('btn-loading');
    }
}

// Enhanced Button Effects
function initializeButtonEffects() {
    // Add hover sound effect (optional - subtle)
    document.querySelectorAll('.btn, .stat-card, tbody tr').forEach(el => {
        el.addEventListener('mouseenter', function() {
            this.style.transition = 'all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1)';
        });
    });
}

// Success Animation Trigger
function triggerSuccessAnimation(element) {
    element.classList.add('success-animate');
    setTimeout(() => element.classList.remove('success-animate'), 500);
}

// Shake Animation for Errors
function triggerShakeAnimation(element) {
    element.classList.add('shake');
    setTimeout(() => element.classList.remove('shake'), 500);
}

// Critical Pulse for urgent items
function addCriticalPulse() {
    document.querySelectorAll('.badge-critical').forEach(badge => {
        badge.closest('tr')?.classList.add('critical-pulse');
    });
}

// Tab Navigation
function initializeTabs() {
    const tabs = document.querySelectorAll('.header nav a');
    tabs.forEach(tab => {
        tab.addEventListener('click', (e) => {
            e.preventDefault();
            const tabId = tab.dataset.tab;
            switchTab(tabId);
        });
    });
}

function switchTab(tabId) {
    // Update nav
    document.querySelectorAll('.header nav a').forEach(t => t.classList.remove('active'));
    document.querySelector(`[data-tab="${tabId}"]`).classList.add('active');
    
    // Update content
    document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
    document.getElementById(tabId).classList.add('active');
    
    currentTab = tabId;
    
    // Refresh data for the active tab
    if (tabId === 'dashboard') loadDashboard();
    if (tabId === 'requests') loadRequests();
    if (tabId === 'volunteers') loadVolunteers();
    if (tabId === 'centers') loadCenters();
    if (tabId === 'assignments') loadAssignments();
}

// Dashboard
function loadDashboard() {
    // Calculate statistics
    const criticalPending = mockData.requests.filter(r => r.status === 'Pending' && r.priority === 'Critical').length;
    const totalPending = mockData.requests.filter(r => r.status === 'Pending').length;
    const activeRescues = mockData.requests.filter(r => r.status === 'Assigned' || r.status === 'In Progress').length;
    const completedToday = mockData.requests.filter(r => r.status === 'Completed').length;
    const availableVolunteers = mockData.volunteers.filter(v => v.status === 'Available').length;
    const nearFullCenters = mockData.centers.filter(c => 
        ((c.totalCapacity - c.availableCapacity) / c.totalCapacity) > 0.8
    ).length;
    
    // Update stats
    document.getElementById('critical-count').textContent = criticalPending;
    document.getElementById('pending-count').textContent = totalPending;
    document.getElementById('active-count').textContent = activeRescues;
    document.getElementById('completed-count').textContent = completedToday;
    document.getElementById('volunteers-count').textContent = availableVolunteers;
    document.getElementById('centers-count').textContent = nearFullCenters;
    
    // Load recent activity
    loadRecentActivity();
}

function loadRecentActivity() {
    const tbody = document.querySelector('#recent-activity-table tbody');
    tbody.innerHTML = '';
    
    // Get recent requests (last 10)
    const recent = [...mockData.requests].reverse().slice(0, 10);
    
    recent.forEach(request => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td>${new Date().toLocaleTimeString()}</td>
            <td>#${request.id}</td>
            <td>${request.person.name}</td>
            <td>${getStatusAction(request.status)}</td>
            <td>${getBadge(request.status, 'status')}</td>
        `;
        tbody.appendChild(tr);
    });
}

function getStatusAction(status) {
    const actions = {
        'Pending': 'Request created',
        'Assigned': 'Volunteer assigned',
        'In Progress': 'Rescue started',
        'Completed': 'Evacuation completed',
        'Cancelled': 'Request cancelled'
    };
    return actions[status] || status;
}

// Load all tables
function loadAllTables() {
    loadRequests();
    loadVolunteers();
    loadCenters();
    loadAssignments();
    
    // Add critical pulse to urgent items
    setTimeout(addCriticalPulse, 100);
}

function refreshData() {
    loadDashboard();
    loadAllTables();
    showAlert('Data refreshed', 'success');
}

// Requests Table
function loadRequests() {
    const tbody = document.querySelector('#requests-table tbody');
    tbody.innerHTML = '';
    
    mockData.requests.forEach(request => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td>#${request.id}</td>
            <td><strong>${request.person.name}</strong><br><small>${request.person.phone}</small></td>
            <td>${request.person.location}</td>
            <td>${getBadge(request.priority, 'priority')}</td>
            <td>${request.disaster}</td>
            <td>${getBadge(request.status, 'status')}</td>
            <td>${request.volunteer || '-'}</td>
            <td>${request.center || '-'}</td>
            <td>
                ${request.status === 'Pending' ? 
                    `<button class="btn btn-success btn-sm" onclick="quickAssign(${request.id})">Assign</button>` : ''}
                ${request.status === 'Assigned' || request.status === 'In Progress' ? 
                    `<button class="btn btn-secondary btn-sm" onclick="showCompleteModal(${request.id})">Complete</button>` : ''}
            </td>
        `;
        tbody.appendChild(tr);
    });
}

function filterRequests() {
    const filter = document.getElementById('request-filter').value;
    const rows = document.querySelectorAll('#requests-table tbody tr');
    
    rows.forEach((row, index) => {
        const request = mockData.requests[index];
        if (filter === 'all' || request.status.toLowerCase().replace(' ', '') === filter) {
            row.style.display = '';
        } else {
            row.style.display = 'none';
        }
    });
}

// Volunteers Table
function loadVolunteers() {
    const tbody = document.querySelector('#volunteers-table tbody');
    tbody.innerHTML = '';
    
    mockData.volunteers.forEach(volunteer => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td>#${volunteer.id}</td>
            <td><strong>${volunteer.name}</strong></td>
            <td>${volunteer.phone}</td>
            <td>${volunteer.skills.join(', ')}</td>
            <td>${volunteer.experience} years</td>
            <td>${getBadge(volunteer.status, 'availability')}</td>
            <td>${volunteer.totalAssignments}</td>
            <td>
                <button class="btn btn-secondary btn-sm" onclick="toggleVolunteerStatus(${volunteer.id})">
                    ${volunteer.status === 'Available' ? 'Set Busy' : 'Set Available'}
                </button>
            </td>
        `;
        tbody.appendChild(tr);
    });
}

function toggleVolunteerStatus(id) {
    const volunteer = mockData.volunteers.find(v => v.id === id);
    if (volunteer) {
        volunteer.status = volunteer.status === 'Available' ? 'Offline' : 'Available';
        loadVolunteers();
        showAlert(`Volunteer ${volunteer.name} is now ${volunteer.status}`, 'success');
    }
}

// Centers Table
function loadCenters() {
    const tbody = document.querySelector('#centers-table tbody');
    tbody.innerHTML = '';
    
    mockData.centers.forEach(center => {
        const occupied = center.totalCapacity - center.availableCapacity;
        const occupancyPct = ((occupied / center.totalCapacity) * 100).toFixed(1);
        const isNearFull = occupancyPct > 80;
        
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td>#${center.id}</td>
            <td><strong>${center.name}</strong></td>
            <td>${center.location}</td>
            <td>${center.totalCapacity}</td>
            <td><span style="color: ${isNearFull ? '#dc3545' : '#28a745'}; font-weight: 600;">${center.availableCapacity}</span></td>
            <td>
                <div style="background: #e9ecef; border-radius: 10px; overflow: hidden;">
                    <div style="background: ${isNearFull ? '#dc3545' : '#28a745'}; width: ${occupancyPct}%; height: 20px;"></div>
                </div>
                <small>${occupancyPct}% occupied</small>
            </td>
            <td>${center.facilities.join(', ')}</td>
            <td>${center.operational ? '✅ Operational' : '❌ Closed'}</td>
        `;
        tbody.appendChild(tr);
    });
}

// Assignments Table
function loadAssignments() {
    const tbody = document.querySelector('#assignments-table tbody');
    tbody.innerHTML = '';
    
    mockData.assignments.forEach(assignment => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td>#${assignment.id}</td>
            <td><strong>${assignment.volunteer}</strong></td>
            <td>${assignment.person}</td>
            <td>${assignment.location}</td>
            <td>${assignment.center}</td>
            <td>${getBadge(assignment.priority, 'priority')}</td>
            <td>${assignment.assignedAt}</td>
            <td>${assignment.hoursActive} hrs</td>
            <td>
                <button class="btn btn-success btn-sm" onclick="completeAssignment(${assignment.id})">Complete</button>
            </td>
        `;
        tbody.appendChild(tr);
    });
}

// Badge helper
function getBadge(value, type) {
    const classes = {
        status: {
            'Pending': 'badge-pending',
            'Assigned': 'badge-assigned',
            'In Progress': 'badge-progress',
            'Completed': 'badge-completed'
        },
        priority: {
            'Critical': 'badge-critical',
            'High': 'badge-high',
            'Medium': 'badge-medium',
            'Low': 'badge-medium'
        },
        availability: {
            'Available': 'badge-available',
            'Busy': 'badge-busy',
            'Offline': 'badge-pending'
        }
    };
    
    const badgeClass = classes[type]?.[value] || 'badge-pending';
    return `<span class="badge ${badgeClass}">${value}</span>`;
}

// Modals
function showNewRequestModal() {
    document.getElementById('newRequestModal').classList.add('active');
}

function showAssignModal() {
    populateAssignDropdowns();
    document.getElementById('assignModal').classList.add('active');
}

function showCompleteModal(requestId) {
    selectedRequestId = requestId;
    document.getElementById('completeModal').classList.add('active');
}

function closeModal(modalId) {
    document.getElementById(modalId).classList.remove('active');
}

function populateAssignDropdowns() {
    // Pending requests
    const pendingSelect = document.getElementById('pendingRequestsSelect');
    pendingSelect.innerHTML = '<option value="">Select Request</option>';
    mockData.requests
        .filter(r => r.status === 'Pending')
        .forEach(r => {
            pendingSelect.innerHTML += `<option value="${r.id}">#${r.id} - ${r.person.name} (${r.priority})</option>`;
        });
    
    // Available volunteers
    const volunteerSelect = document.getElementById('availableVolunteersSelect');
    volunteerSelect.innerHTML = '<option value="">Select Volunteer</option>';
    mockData.volunteers
        .filter(v => v.status === 'Available')
        .forEach(v => {
            volunteerSelect.innerHTML += `<option value="${v.id}">${v.name} - ${v.skills.join(', ')}</option>`;
        });
    
    // Relief centers
    const centerSelect = document.getElementById('reliefCentersSelect');
    centerSelect.innerHTML = '<option value="">Select Center</option>';
    mockData.centers
        .filter(c => c.availableCapacity > 0)
        .forEach(c => {
            centerSelect.innerHTML += `<option value="${c.id}">${c.name} (${c.availableCapacity} available)</option>`;
        });
}

// Form submissions
function submitNewRequest() {
    const form = document.getElementById('newRequestForm');
    const submitBtn = form.querySelector('button[type="submit"]') || document.querySelector('#newRequestModal .btn-primary');
    
    // Validation
    const personName = form.querySelector('[name="personName"]').value;
    const personPhone = form.querySelector('[name="personPhone"]').value;
    const personLocation = form.querySelector('[name="personLocation"]').value;
    
    if (!personName || !personPhone || !personLocation) {
        triggerShakeAnimation(form);
        showToast('Please fill in all required fields', 'error');
        return;
    }
    
    // Set loading state
    if (submitBtn) setButtonLoading(submitBtn, true);
    
    // Simulate API delay
    setTimeout(() => {
        const formData = new FormData(form);
        
        // Create new request
        const newRequest = {
            id: mockData.requests.length + 1,
            person: {
                name: formData.get('personName'),
                phone: formData.get('personPhone'),
                location: formData.get('personLocation'),
                specialNeeds: formData.get('specialNeeds')
            },
            priority: formData.get('priority'),
            disaster: 'Hurricane Alpha', // Simplified
            status: 'Pending',
            volunteer: null,
            center: null
        };
        
        mockData.requests.unshift(newRequest);
        
        closeModal('newRequestModal');
        form.reset();
        if (submitBtn) setButtonLoading(submitBtn, false);
        loadAllTables();
        
        // Trigger success animation on the first stat card
        const criticalCard = document.querySelector('.stat-card.critical');
        if (criticalCard) triggerSuccessAnimation(criticalCard);
        
        showToast('✨ Evacuation request created successfully!', 'success');
    }, 800);
}

function submitAssignment() {
    const form = document.getElementById('assignForm');
    const submitBtn = document.querySelector('#assignModal .btn-success');
    const formData = new FormData(form);
    
    const requestId = parseInt(formData.get('requestId'));
    const volunteerId = parseInt(formData.get('volunteerId'));
    const centerId = parseInt(formData.get('centerId'));
    
    if (!requestId || !volunteerId || !centerId) {
        const errorDiv = document.getElementById('assign-error');
        errorDiv.style.display = 'block';
        errorDiv.textContent = '⚠️ Please select all fields';
        triggerShakeAnimation(form);
        return;
    }
    
    // Set loading state
    if (submitBtn) setButtonLoading(submitBtn, true);
    
    // Simulate API delay
    setTimeout(() => {
        // Get objects
        const request = mockData.requests.find(r => r.id === requestId);
        const volunteer = mockData.volunteers.find(v => v.id === volunteerId);
        const center = mockData.centers.find(c => c.id === centerId);
        
        // Update request
        request.status = 'Assigned';
        request.volunteer = volunteer.name;
        request.center = center.name;
        
        // Update volunteer
        volunteer.status = 'Busy';
        volunteer.totalAssignments++;
        
        // Update center
        center.availableCapacity--;
        
        // Create assignment
        const newAssignment = {
            id: mockData.assignments.length + 1,
            volunteer: volunteer.name,
            person: request.person.name,
            location: request.person.location,
            center: center.name,
            priority: request.priority,
            assignedAt: new Date().toLocaleString(),
            hoursActive: 0
        };
        mockData.assignments.push(newAssignment);
        
        closeModal('assignModal');
        form.reset();
        document.getElementById('assign-error').style.display = 'none';
        if (submitBtn) setButtonLoading(submitBtn, false);
        loadAllTables();
        
        // Trigger success animation
        const activeCard = document.querySelector('.stat-card.info');
        if (activeCard) triggerSuccessAnimation(activeCard);
        
        showToast(`🚑 Volunteer ${volunteer.name} assigned successfully!`, 'success');
    }, 1000);
}

function confirmComplete() {
    if (!selectedRequestId) return;
    
    const request = mockData.requests.find(r => r.id === selectedRequestId);
    if (request) {
        request.status = 'Completed';
        
        // Free up volunteer
        const volunteer = mockData.volunteers.find(v => v.name === request.volunteer);
        if (volunteer) {
            volunteer.status = 'Available';
        }
        
        // Remove from active assignments
        mockData.assignments = mockData.assignments.filter(a => a.person !== request.person.name);
        
        loadAllTables();
        showAlert(`Evacuation #${selectedRequestId} completed!`, 'success');
    }
    
    closeModal('completeModal');
    selectedRequestId = null;
}

// Quick actions
function quickAssign(requestId) {
    const request = mockData.requests.find(r => r.id === requestId);
    const availableVolunteer = mockData.volunteers.find(v => v.status === 'Available');
    const availableCenter = mockData.centers.find(c => c.availableCapacity > 0);
    
    if (!availableVolunteer) {
        showAlert('No available volunteers!', 'danger');
        return;
    }
    if (!availableCenter) {
        showAlert('No relief centers with available capacity!', 'danger');
        return;
    }
    
    // Auto-assign
    request.status = 'Assigned';
    request.volunteer = availableVolunteer.name;
    request.center = availableCenter.name;
    
    availableVolunteer.status = 'Busy';
    availableVolunteer.totalAssignments++;
    availableCenter.availableCapacity--;
    
    const newAssignment = {
        id: mockData.assignments.length + 1,
        volunteer: availableVolunteer.name,
        person: request.person.name,
        location: request.person.location,
        center: availableCenter.name,
        priority: request.priority,
        assignedAt: new Date().toLocaleString(),
        hoursActive: 0
    };
    mockData.assignments.push(newAssignment);
    
    loadAllTables();
    showAlert(`Auto-assigned: ${availableVolunteer.name} → ${request.person.name}`, 'success');
}

function completeAssignment(assignmentId) {
    const assignment = mockData.assignments.find(a => a.id === assignmentId);
    if (assignment) {
        const request = mockData.requests.find(r => r.person.name === assignment.person);
        if (request) {
            request.status = 'Completed';
            
            const volunteer = mockData.volunteers.find(v => v.name === assignment.volunteer);
            if (volunteer) volunteer.status = 'Available';
            
            mockData.assignments = mockData.assignments.filter(a => a.id !== assignmentId);
            
            loadAllTables();
            showAlert(`Assignment #${assignmentId} completed!`, 'success');
        }
    }
}

// Alert system
function showAlert(message, type) {
    const container = document.getElementById('alert-container');
    const alert = document.createElement('div');
    alert.className = `alert alert-${type}`;
    alert.innerHTML = type === 'success' ? `✅ ${message}` : `⚠️ ${message}`;
    container.appendChild(alert);
    
    setTimeout(() => {
        alert.remove();
    }, 5000);
}

// =====================================================
// INTERACTIVE FEATURES
// =====================================================

// Toast Notification System
function showToast(message, type = 'info', duration = 5000) {
    const container = document.getElementById('toast-container');
    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    
    const icons = {
        success: '✅',
        error: '❌',
        warning: '⚠️',
        info: 'ℹ️'
    };
    
    toast.innerHTML = `
        <span style="font-size: 1.25rem;">${icons[type]}</span>
        <span>${message}</span>
    `;
    
    container.appendChild(toast);
    
    // Play notification sound (if enabled)
    playNotificationSound(type);
    
    setTimeout(() => {
        toast.style.opacity = '0';
        toast.style.transform = 'translateX(100%)';
        setTimeout(() => toast.remove(), 300);
    }, duration);
}

// Sound effects for notifications
function playNotificationSound(type) {
    // Create audio context for simple beep
    try {
        const audioContext = new (window.AudioContext || window.webkitAudioContext)();
        const oscillator = audioContext.createOscillator();
        const gainNode = audioContext.createGain();
        
        oscillator.connect(gainNode);
        gainNode.connect(audioContext.destination);
        
        const frequencies = {
            success: 880,  // A5
            error: 220,     // A3
            warning: 440,   // A4
            info: 660       // E5
        };
        
        oscillator.frequency.value = frequencies[type] || 440;
        gainNode.gain.value = 0.1;
        
        oscillator.start();
        oscillator.stop(audioContext.currentTime + 0.1);
    } catch (e) {
        // Audio not supported, silently fail
    }
}

// Collapsible Sections
function toggleSection(header) {
    const content = header.nextElementSibling;
    const arrow = header.querySelector('span');
    
    if (content.classList.contains('collapsed')) {
        content.classList.remove('collapsed');
        content.style.maxHeight = content.scrollHeight + 'px';
        arrow.textContent = '▼';
    } else {
        content.classList.add('collapsed');
        content.style.maxHeight = '0';
        arrow.textContent = '▶';
    }
}

// Search Functionality
function searchRequests() {
    const query = document.getElementById('requestSearch').value.toLowerCase();
    const rows = document.querySelectorAll('#requests-table tbody tr');
    
    rows.forEach((row, index) => {
        const request = mockData.requests[index];
        const searchable = `
            ${request.person.name} 
            ${request.person.location} 
            ${request.disaster} 
            ${request.priority}
            ${request.status}
        `.toLowerCase();
        
        row.style.display = searchable.includes(query) ? '' : 'none';
    });
}

// Filter by Priority (click on stat card)
function filterByPriority(priority) {
    switchTab('requests');
    document.getElementById('request-filter').value = 'all';
    
    // Filter table rows
    setTimeout(() => {
        const rows = document.querySelectorAll('#requests-table tbody tr');
        rows.forEach((row, index) => {
            const request = mockData.requests[index];
            row.style.display = request.priority === priority ? '' : 'none';
        });
        
        showToast(`Showing ${priority} priority requests`, 'info');
    }, 100);
}

// Filter by Status (click on stat card)
function filterByStatus(status) {
    switchTab('requests');
    
    const filterMap = {
        'Completed': 'completed',
        'Active': 'assigned',
        'Pending': 'pending'
    };
    
    document.getElementById('request-filter').value = filterMap[status] || 'all';
    filterRequests();
    
    showToast(`Showing ${status} requests`, 'info');
}

// Keyboard Shortcuts
document.addEventListener('keydown', (e) => {
    // Ctrl/Cmd + R for refresh
    if ((e.ctrlKey || e.metaKey) && e.key === 'r') {
        e.preventDefault();
        refreshData();
    }
    
    // Escape to close modals
    if (e.key === 'Escape') {
        document.querySelectorAll('.modal-overlay').forEach(m => m.classList.remove('active'));
    }
    
    // Ctrl/Cmd + N for new request
    if ((e.ctrlKey || e.metaKey) && e.key === 'n') {
        e.preventDefault();
        showNewRequestModal();
    }
});

// Real-time Clock
function updateClock() {
    const now = new Date();
    document.getElementById('last-updated').textContent = now.toLocaleTimeString();
}

setInterval(updateClock, 1000);

// Simulate Real-time Updates
function simulateRealtimeUpdate() {
    // Randomly update data to simulate real-time changes
    if (Math.random() > 0.7) {
        // Add a new request occasionally
        const newRequest = {
            id: mockData.requests.length + 1,
            person: { 
                name: `Emergency Request ${mockData.requests.length + 1}`, 
                phone: '+1-555-9999', 
                location: 'Unknown Location',
                specialNeeds: 'Unknown'
            },
            priority: ['Critical', 'High', 'Medium'][Math.floor(Math.random() * 3)],
            disaster: 'Hurricane Alpha',
            status: 'Pending',
            volunteer: null,
            center: null
        };
        
        mockData.requests.unshift(newRequest);
        
        // Show notification
        showToast(`New ${newRequest.priority} priority request received!`, 
                  newRequest.priority === 'Critical' ? 'error' : 'warning', 
                  8000);
        
        // Update UI
        loadDashboard();
        loadRequests();
    }
}

// Start real-time simulation (every 30 seconds)
setInterval(simulateRealtimeUpdate, 30000);

// Close modals on outside click
window.onclick = function(event) {
    if (event.target.classList.contains('modal-overlay')) {
        event.target.classList.remove('active');
    }
}

// Override showAlert to also show toast
const originalShowAlert = showAlert;
showAlert = function(message, type) {
    originalShowAlert(message, type);
    showToast(message, type);
}

// Export functions for console testing
window.mockData = mockData;
window.refreshData = refreshData;
window.showToast = showToast;
window.toggleSection = toggleSection;
window.filterByPriority = filterByPriority;
window.filterByStatus = filterByStatus;
window.searchRequests = searchRequests;
window.setButtonLoading = setButtonLoading;
window.triggerSuccessAnimation = triggerSuccessAnimation;
window.triggerShakeAnimation = triggerShakeAnimation;
window.initializeRippleEffects = initializeRippleEffects;
window.logout = logout;
