document.addEventListener('DOMContentLoaded', () => {
    const loginForm = document.getElementById('login-form');
    const errorBox = document.getElementById('error-message');

    function showError(msg) {
        const textEl = document.getElementById('error-text');
        if (textEl) textEl.innerText = msg;
        else errorBox.innerText = msg;
        errorBox.classList.remove('hidden');
    }

    function hideError() {
        errorBox.classList.add('hidden');
    }

    // Check if already logged in
    const user = JSON.parse(localStorage.getItem('careUser') || 'null');
    if (user) {
        if (user.ROLE === 'ADMIN') window.location.href = 'admin.html';
        else window.location.href = 'user.html';
    }

    loginForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        const formData = new FormData(loginForm);
        const data = Object.fromEntries(formData.entries());

        const btn = loginForm.querySelector('button[type="submit"]');
        const originalText = btn.innerText;
        btn.innerText = 'Signing In...';
        btn.disabled = true;
        hideError();

        try {
            const res = await fetch('/api/login', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });

            const result = await res.json();

            if (res.ok && result.success) {
                localStorage.setItem('careUser', JSON.stringify(result.user));
                if (result.user.ROLE === 'ADMIN') {
                    window.location.href = 'admin.html';
                } else {
                    window.location.href = 'user.html';
                }
            } else {
                showError(result.message || 'Invalid credentials. Please try again.');
            }
        } catch (err) {
            console.error(err);
            showError('Network error. Please check your connection.');
        } finally {
            btn.innerText = originalText;
            btn.disabled = false;
        }
    });
});
