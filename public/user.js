document.addEventListener('DOMContentLoaded', () => {
    // Auth Check
    const user = JSON.parse(localStorage.getItem('careUser') || 'null');
    if (!user || user.ROLE !== 'USER') {
        window.location.href = 'index.html';
        return;
    }

    // Update UI with user info
    const userDisplay = document.getElementById('user-display');
    if (userDisplay) userDisplay.innerText = `Welcome, ${user.NAME}`;

    // Logout
    document.getElementById('logout-btn').addEventListener('click', () => {
        localStorage.removeItem('careUser');
        window.location.href = 'index.html';
    });

    const API_BASE = '/api';
    const roomsGrid = document.getElementById('rooms-grid');
    const modalOverlay = document.getElementById('modal-overlay');
    const bookingModal = document.getElementById('booking-modal');
    const bookingForm = document.getElementById('booking-form');
    const bookRoomId = document.getElementById('book-room-id');
    const bookGuestId = document.getElementById('book-guest-id');
    const bookTotalAmount = document.getElementById('book-total-amount');
    const totalAmountDisplay = document.getElementById('total-amount-display');
    const servicesContainer = document.getElementById('services-container');

    // Set patient ID from logged in user
    bookGuestId.value = user.PATIENTID;

    let currentRoomPrice = 0;

    // Load Medicines
    async function loadServices() {
        try {
            const res = await fetch(`${API_BASE}/services`);
            const services = await res.json();
            
            servicesContainer.innerHTML = '';
            services.forEach(srv => {
                const label = document.createElement('label');
                label.className = 'flex items-center gap-3 p-3 bg-surface-container rounded-lg border border-outline-variant/30 hover:border-primary transition-all cursor-pointer';
                label.innerHTML = `
                    <input type="checkbox" name="services" value="${srv.medicineID}" data-price="${srv.price}" class="service-checkbox w-5 h-5 rounded border-outline-variant text-primary focus:ring-primary">
                    <div class="flex-grow">
                        <div class="font-label-sm text-on-surface">${srv.name}</div>
                        <div class="text-[12px] text-on-surface-variant">+Rs. ${srv.price}</div>
                    </div>
                `;
                servicesContainer.appendChild(label);
            });

            // Listen for changes to recalculate
            document.querySelectorAll('.service-checkbox').forEach(cb => {
                cb.addEventListener('change', calculateTotal);
            });
        } catch (err) {
            console.error('Error fetching services:', err);
            servicesContainer.innerHTML = '<span class="text-error italic">Failed to load services.</span>';
        }
    }

    // Calculate Total
    function calculateTotal() {
        const checkInVal = document.getElementById('book-checkin').value;
        const checkOutVal = document.getElementById('book-checkout').value;
        
        let nights = 1;
        // In hospital mode, nights calculation is not needed for simple appts
        // but we keep the logic structure if price is based on slots

        let total = currentRoomPrice * nights;

        document.querySelectorAll('.service-checkbox:checked').forEach(cb => {
            total += Number(cb.getAttribute('data-price'));
        });

        bookTotalAmount.value = total;
        totalAmountDisplay.innerText = `Rs. ${total}`;
    }

    // Listen to date changes
    document.getElementById('book-checkin').addEventListener('change', calculateTotal);
    document.getElementById('book-checkout').addEventListener('change', calculateTotal);

    // Load available rooms
    async function loadRooms() {
        try {
            const res = await fetch(`${API_BASE}/available-rooms`);
            const rooms = await res.json();
            
            roomsGrid.innerHTML = '';
            if (rooms.length === 0) {
                roomsGrid.innerHTML = '<div class="col-span-full py-12 text-center text-on-surface-variant italic">No rooms available at the moment. Please check back later.</div>';
                return;
            }

            rooms.forEach((room, index) => {
                const card = document.createElement('div');
                card.className = 'group bg-surface rounded-xl overflow-hidden shadow-[0_4px_20px_rgba(10,25,47,0.04)] hover:shadow-[0_12px_30px_rgba(10,25,47,0.08)] transition-all duration-300 border border-outline-variant/30 flex flex-col';
                card.innerHTML = `
                    <div class="p-6 flex flex-col flex-grow">
                        <div class="flex justify-between items-start mb-4">
                            <div>
                                <h3 class="font-headline-md text-on-surface mb-1">${room.doctorName}</h3>
                                <p class="font-body-md text-on-surface-variant flex items-center gap-1">
                                    <span class="material-symbols-outlined text-sm">medical_services</span>
                                    ${room.departmentName}
                                </p>
                            </div>
                            <div class="bg-surface-container-high px-3 py-1 rounded-full text-[12px] font-bold text-primary">
                                Available
                            </div>
                        </div>
                        
                        <div class="space-y-3 mb-6">
                            <div class="flex items-center gap-2 text-on-surface-variant font-body-md">
                                <span class="material-symbols-outlined text-sm">school</span>
                                <span>Specialization: ${room.qualification}</span>
                            </div>
                            <div class="flex items-center gap-2 text-on-surface-variant font-body-md">
                                <span class="material-symbols-outlined text-sm">star</span>
                                <span>Doctor Rating: ${room.doctorRating}/5</span>
                            </div>
                        </div>

                        <div class="mt-auto pt-4 border-t border-outline-variant/30 flex justify-between items-center">
                            <div>
                                <span class="font-headline-md text-on-surface text-xl">Rs. ${room.doctorRate}</span>
                                <span class="font-body-md text-on-surface-variant text-sm">/visit</span>
                            </div>
                            <button class="bg-primary text-on-primary font-label-sm text-label-sm px-4 py-2 rounded hover:opacity-90 transition-opacity book-btn" 
                                data-room="${room.roomID}" data-price="${room.doctorRate}">Book Appt</button>
                        </div>
                    </div>
                `;
                roomsGrid.appendChild(card);
            });

            // Add event listeners to book buttons
            document.querySelectorAll('.book-btn').forEach(btn => {
                btn.addEventListener('click', (e) => {
                    const roomId = e.target.getAttribute('data-room');
                    currentRoomPrice = Number(e.target.getAttribute('data-price'));
                    openBookingModal(roomId);
                });
            });

        } catch (err) {
            console.error('Error fetching rooms:', err);
            roomsGrid.innerHTML = '<div class="col-span-full py-12 text-center text-error italic">Failed to load rooms. Please refresh the page.</div>';
        }
    }

    // Step Navigation Logic
    let currentStep = 1;
    const step1 = document.getElementById('form-step-1');
    const step2 = document.getElementById('form-step-2');
    const step1Ind = document.getElementById('step-1-indicator');
    const step2Ind = document.getElementById('step-2-indicator');
    const progressBar = document.getElementById('progress-bar');
    const step2Trigger = document.getElementById('step-2-trigger');

    window.goToStep = (step) => {
        if (step === 2 && !validateStep1()) return;
        
        currentStep = step;
        updateStepUI();
    };

    window.nextStep = () => {
        if (validateStep1()) {
            currentStep = 2;
            updateStepUI();
        }
    };

    window.prevStep = () => {
        currentStep = 1;
        updateStepUI();
    };

    function validateStep1() {
        const reason = bookingForm.querySelector('[name="noOfGuests"]').value;
        const date = bookingForm.querySelector('[name="checkInDate"]').value;
        const time = bookingForm.querySelector('[name="checkOutDate"]').value;
        
        if (!reason || !date || !time) {
            alert('Please fill in all details before proceeding.');
            return false;
        }
        return true;
    }

    function updateStepUI() {
        if (currentStep === 1) {
            step1.classList.remove('hidden');
            step2.classList.add('hidden');
            
            step1Ind.classList.add('bg-primary', 'text-on-primary', 'shadow-lg');
            step1Ind.classList.remove('bg-surface-container-high', 'text-on-surface-variant');
            
            step2Ind.classList.remove('bg-primary', 'text-on-primary', 'shadow-lg');
            step2Ind.classList.add('bg-surface-container-high', 'text-on-surface-variant');
            
            progressBar.style.width = '0%';
            step2Trigger.classList.add('cursor-not-allowed');
            step2Trigger.classList.remove('cursor-pointer');
        } else {
            step1.classList.add('hidden');
            step2.classList.remove('hidden');
            
            step1Ind.classList.remove('bg-primary', 'text-on-primary', 'shadow-lg');
            step1Ind.classList.add('bg-surface-container-high', 'text-on-surface-variant');
            
            step2Ind.classList.add('bg-primary', 'text-on-primary', 'shadow-lg');
            step2Ind.classList.remove('bg-surface-container-high', 'text-on-surface-variant');
            
            progressBar.style.width = '100%';
            step2Trigger.classList.remove('cursor-not-allowed');
            step2Trigger.classList.add('cursor-pointer');
        }
    }

    // Modal logic
    function openBookingModal(roomId) {
        bookRoomId.value = roomId;
        currentStep = 1;
        updateStepUI();
        modalOverlay.classList.remove('hidden');
        modalOverlay.classList.add('flex');
        calculateTotal();
    }

    function closeModal() {
        modalOverlay.classList.remove('flex');
        modalOverlay.classList.add('hidden');
        bookingForm.reset();
        currentStep = 1;
        updateStepUI();
        // Uncheck all checkboxes
        document.querySelectorAll('.service-checkbox').forEach(cb => cb.checked = false);
        calculateTotal();
    }

    document.querySelectorAll('[data-modal="booking-modal"]').forEach(btn => {
        btn.addEventListener('click', closeModal);
    });

    modalOverlay.addEventListener('click', (e) => {
        if (e.target === modalOverlay || e.target.id === 'modal-backdrop') closeModal();
    });

    // Handle booking submission
    bookingForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        const formData = new FormData(bookingForm);
        const data = Object.fromEntries(formData.entries());
        data.services = formData.getAll('services'); // Fix array extraction
        data.amount = bookTotalAmount.value; // Ensure amount is set
        data.guestID = user.PATIENTID;
        data.roomID = bookRoomId.value;

        const btn = bookingForm.querySelector('button[type="submit"]');
        const originalText = btn.innerText;
        btn.innerText = 'Confirming...';
        btn.disabled = true;

        try {
            const res = await fetch(`${API_BASE}/reservations`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });

            if (res.ok) {
                alert('Appointment confirmed successfully!');
                closeModal();
                loadRooms(); // Refresh available doctors
            } else {
                alert('Error confirming appointment.');
            }
        } catch (err) {
            console.error(err);
            alert('Error confirming appointment.');
        } finally {
            btn.innerText = originalText;
            btn.disabled = false;
        }
    });

    // Initialize
    loadRooms();
    loadServices();
});

