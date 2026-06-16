document.addEventListener('DOMContentLoaded', () => {
    const registerForm = document.getElementById('register-form');

    function showError(msg) {
        const errBox = document.getElementById('error-message');
        const errText = document.getElementById('error-text');
        if (errText) errText.innerText = msg;
        errBox.classList.remove('hidden');
        errBox.classList.add('flex');
        document.getElementById('success-message').classList.add('hidden');
        document.getElementById('success-message').classList.remove('flex');
    }

    function showSuccess() {
        const successBox = document.getElementById('success-message');
        successBox.classList.remove('hidden');
        successBox.classList.add('flex');
        document.getElementById('error-message').classList.add('hidden');
        document.getElementById('error-message').classList.remove('flex');
    }

    function hideAll() {
        ['error-message', 'success-message'].forEach(id => {
            document.getElementById(id).classList.add('hidden');
            document.getElementById(id).classList.remove('flex');
        });
    }

    registerForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        const data = Object.fromEntries(new FormData(registerForm).entries());

        const btn = registerForm.querySelector('button[type="submit"]');
        const originalText = btn.innerText;
        btn.innerText = 'Creating Account...';
        btn.disabled = true;
        hideAll();

        try {
            const res = await fetch('/api/guests', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });

            const result = await res.json();

            if (res.ok && result.success) {
                showSuccess();
                setTimeout(() => {
                    window.location.href = 'index.html';
                }, 2000);
            } else {
                showError(result.error || 'Registration failed. Please try again.');
                btn.innerText = originalText;
                btn.disabled = false;
            }
        } catch (err) {
            console.error(err);
            showError('Network error. Please check your connection.');
            btn.innerText = originalText;
            btn.disabled = false;
        }
    });
});
