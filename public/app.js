document.addEventListener('DOMContentLoaded', () => {
    // Auth Check
    const user = JSON.parse(localStorage.getItem('careUser') || 'null');
    if (!user || user.ROLE !== 'ADMIN') {
        window.location.href = 'index.html';
        return;
    }

    // Update UI with user info
    const adminName = document.querySelector('.font-semibold.text-white.truncate');
    if (adminName) adminName.innerText = user.NAME;

    // Logout Button
    document.getElementById('logout-btn').addEventListener('click', () => {
        localStorage.removeItem('careUser');
        window.location.href = 'index.html';
    });

    // Navigation logic
    const navLinks = document.querySelectorAll('.nav-link');
    const viewSections = document.querySelectorAll('.view-section');
    const pageTitle = document.getElementById('page-title');

    navLinks.forEach(link => {
        link.addEventListener('click', (e) => {
            e.preventDefault();
            
            // Toggle classes for navigation links
            navLinks.forEach(l => {
                l.classList.remove('active', 'bg-primary', 'text-on-primary');
                l.classList.add('text-slate-400', 'hover:text-white', 'hover:bg-slate-800');
            });
            
            link.classList.add('active', 'bg-primary', 'text-on-primary');
            link.classList.remove('text-slate-400', 'hover:text-white', 'hover:bg-slate-800');
            
            // Toggle view sections
            viewSections.forEach(s => s.classList.remove('active'));
            const targetId = link.getAttribute('data-target');
            const targetSection = document.getElementById(targetId);
            targetSection.classList.add('active');

            // Update page title
            const labelSpan = link.querySelector('.font-label-sm');
            if (labelSpan && pageTitle) {
                pageTitle.innerText = labelSpan.innerText + (labelSpan.innerText === 'Dashboard' ? ' Overview' : '');
            }

            // Load data based on view
            loadDataForView(targetId);
        });
    });

    // API Base URL
    const API_BASE = '/api';

    // Helper to fetch and render table rows
    async function fetchAndRenderTable(endpoint, tableId, rowRenderer) {
        try {
            const response = await fetch(`${API_BASE}/${endpoint}`);
            const data = await response.json();
            const tbody = document.querySelector(`#${tableId} tbody`);
            if (!tbody) return;
            tbody.innerHTML = ''; // Clear existing
            
            if (data.length === 0) {
                tbody.innerHTML = `<tr><td colspan="10" class="py-12 text-center text-on-surface-variant italic">No data available</td></tr>`;
                return;
            }

            data.forEach(item => {
                const tr = document.createElement('tr');
                tr.className = 'hover:bg-surface-container-low transition-colors border-b border-outline-variant/10 last:border-0';
                tr.innerHTML = rowRenderer(item);
                tbody.appendChild(tr);
            });
        } catch (error) {
            console.error(`Error fetching ${endpoint}:`, error);
        }
    }

    // Format date string safely
    function formatDate(dateString) {
        if (!dateString) return 'N/A';
        const d = new Date(dateString);
        return d.toLocaleDateString();
    }

    // View data loaders
    async function loadDashboardStats() {
        try {
            const response = await fetch(`${API_BASE}/stats`);
            const stats = await response.json();
            
            // Animate counters
            animateCounter('stat-hotels', stats.hotels || 0);
            animateCounter('stat-rooms', stats.rooms || 0);
            animateCounter('stat-guests', stats.guests || 0);
            animateCounter('stat-reservations', stats.reservations || 0);

            // Load recent appointments in dashboard
            fetchAndRenderTable('reservations', 'recent-reservations-table', (res) => `
                <td class="py-4 px-6 text-sm font-medium text-on-surface">#${res.reservationID}</td>
                <td class="py-4 px-6 text-sm text-on-surface-variant">${res.patientName}</td>
                <td class="py-4 px-6 text-sm text-on-surface-variant">${res.departmentName}</td>
                <td class="py-4 px-6 text-sm">
                    <span class="bg-surface-container-highest text-on-surface-variant px-2.5 py-0.5 rounded-full text-[11px] font-bold uppercase tracking-wider">${formatDate(res.appointmentDate)}</span>
                </td>
            `);
        } catch (error) {
            console.error('Error fetching stats:', error);
        }
    }

    function loadGuests() {
        fetchAndRenderTable('guests', 'guests-table', (g) => `
            <td class="py-4 px-6 text-sm font-medium text-on-surface">#${g.patientID}</td>
            <td class="py-4 px-6 text-sm text-on-surface font-semibold">${g.name}</td>
            <td class="py-4 px-6 text-sm text-on-surface-variant">${g.email || 'N/A'}</td>
            <td class="py-4 px-6 text-sm text-on-surface-variant">${g.phone || 'N/A'}</td>
        `);
    }

    function loadHotels() {
        fetchAndRenderTable('hotels', 'hotels-table', (h) => `
            <td class="py-4 px-6 text-sm font-medium text-on-surface">#${h.departmentID}</td>
            <td class="py-4 px-6 text-sm text-on-surface font-semibold">${h.name}</td>
            <td class="py-4 px-6 text-sm text-on-surface-variant">${h.location || 'N/A'}</td>
        `);
    }

    function loadRooms() {
        fetchAndRenderTable('rooms', 'rooms-table', (r) => `
            <td class="py-4 px-6 text-sm font-medium text-on-surface">#${r.roomID}</td>
            <td class="py-4 px-6 text-sm text-on-surface-variant">${r.wardName}</td>
            <td class="py-4 px-6 text-sm text-on-surface-variant">${r.roomNumber}</td>
            <td class="py-4 px-6 text-sm text-primary font-bold">${r.type}</td>
        `);
    }

    function loadReservations() {
        fetchAndRenderTable('reservations', 'reservations-table', (res) => `
            <td class="py-4 px-6 text-sm font-medium text-on-surface">#${res.reservationID}</td>
            <td class="py-4 px-6 text-sm text-on-surface font-semibold">${res.patientName}</td>
            <td class="py-4 px-6 text-sm text-on-surface-variant">${res.departmentName}</td>
            <td class="py-4 px-6 text-sm text-on-surface-variant">${res.doctorName}</td>
            <td class="py-4 px-6 text-sm text-on-surface-variant">${res.reason}</td>
            <td class="py-4 px-6 text-sm">
                <span class="bg-surface-container-highest text-on-surface-variant px-2.5 py-0.5 rounded-full text-[11px] font-bold uppercase tracking-wider">${formatDate(res.appointmentDate)}</span>
            </td>
            <td class="py-4 px-6 text-sm text-on-surface-variant font-medium">${res.appointmentTime}</td>
        `);
    }

    // Router
    function loadDataForView(viewId) {
        switch(viewId) {
            case 'dashboard-view':
                loadDashboardStats();
                break;
            case 'guests-view':
                loadGuests();
                break;
            case 'hotels-view':
                loadHotels();
                break;
            case 'rooms-view':
                loadRooms();
                break;
            case 'reservations-view':
                loadReservations();
                break;
        }
    }

    // Number animation helper
    function animateCounter(id, target) {
        const element = document.getElementById(id);
        if (!element) return;
        const duration = 1000;
        const frames = 30;
        const step = target / frames;
        let current = 0;
        
        const timer = setInterval(() => {
            current += step;
            if (current >= target) {
                element.innerText = target;
                clearInterval(timer);
            } else {
                element.innerText = Math.floor(current);
            }
        }, duration / frames);
    }

    // Initialize initial view
    loadDashboardStats();

    // ==========================================
    // Modals and Data Insertion Logic
    // ==========================================
    const modalOverlay = document.getElementById('modal-overlay');

    function openModal(modalId) {
        modalOverlay.style.display = 'flex';
        // Hide all modals first
        document.querySelectorAll('.relative.w-full.bg-surface').forEach(m => m.classList.add('hidden'));
        // Show specific modal
        const targetModal = document.getElementById(modalId);
        if (targetModal) targetModal.classList.remove('hidden');
        
        // Populate dropdowns if needed
        if (modalId === 'room-modal') populateHotelSelect('room-hotel-select');
        if (modalId === 'reservation-modal') {
            populateGuestSelect('res-guest-select');
            populateRoomSelect('res-room-select');
        }
    }

    function closeModal() {
        modalOverlay.style.display = 'none';
        document.querySelectorAll('.relative.w-full.bg-surface').forEach(m => m.classList.add('hidden'));
    }

    document.querySelectorAll('[data-modal]').forEach(btn => {
        btn.addEventListener('click', closeModal);
    });

    modalOverlay.addEventListener('click', (e) => {
        if (e.target === modalOverlay || e.target.classList.contains('backdrop-blur-sm')) closeModal();
    });

    document.getElementById('add-guest-btn').addEventListener('click', () => openModal('guest-modal'));
    document.getElementById('add-hotel-btn').addEventListener('click', () => openModal('hotel-modal'));
    document.getElementById('add-room-btn').addEventListener('click', () => openModal('room-modal'));
    document.getElementById('add-reservation-btn').addEventListener('click', () => openModal('reservation-modal'));

    // Populate Selects
    async function populateHotelSelect(selectId) {
        const select = document.getElementById(selectId);
        const res = await fetch(`${API_BASE}/hotels`);
        const hotels = await res.json();
        select.innerHTML = '<option value="">-- Select Ward --</option>' + hotels.map(h => `<option value="${h.DEPARTMENTID}">${h.NAME}</option>`).join('');
    }

    async function populateGuestSelect(selectId) {
        const select = document.getElementById(selectId);
        const res = await fetch(`${API_BASE}/guests`);
        const guests = await res.json();
        select.innerHTML = '<option value="">-- Select Patient --</option>' + guests.map(g => `<option value="${g.PATIENTID}">${g.NAME}</option>`).join('');
    }

    async function populateRoomSelect(selectId) {
        const select = document.getElementById(selectId);
        const res = await fetch(`${API_BASE}/rooms`);
        const rooms = await res.json();
        select.innerHTML = '<option value="">-- Select Doctor --</option>' + rooms.map(r => `<option value="${r.ROOMID}">${r.DOCTORNAME} (${r.DEPARTMENTNAME})</option>`).join('');
    }

    // Handle form submissions
    async function handleFormSubmit(e, endpoint, callback) {
        e.preventDefault();
        const form = e.target;
        const formData = new FormData(form);
        const data = Object.fromEntries(formData.entries());

        const btn = form.querySelector('button[type="submit"]');
        const originalText = btn.innerText;
        btn.innerText = 'Saving...';
        btn.disabled = true;

        try {
            const res = await fetch(`${API_BASE}/${endpoint}`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });

            if (res.ok) {
                closeModal();
                form.reset();
                if (callback) callback();
            } else {
                alert('Error saving data');
            }
        } catch (err) {
            console.error(err);
            alert('Error saving data');
        } finally {
            btn.innerText = originalText;
            btn.disabled = false;
        }
    }

    document.getElementById('guest-form').addEventListener('submit', (e) => handleFormSubmit(e, 'guests', loadGuests));
    document.getElementById('hotel-form').addEventListener('submit', (e) => handleFormSubmit(e, 'hotels', loadHotels));
    document.getElementById('room-form').addEventListener('submit', (e) => handleFormSubmit(e, 'rooms', loadRooms));
    document.getElementById('reservation-form').addEventListener('submit', (e) => handleFormSubmit(e, 'reservations', loadReservations));

});

