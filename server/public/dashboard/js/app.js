// Shared App Logic
const API_URL = '/api';
const DASHBOARD_ASSETS = '/dashboard/assets';
const SYSTEM_ADMIN_AVATAR = `${DASHBOARD_ASSETS}/system-admin.png`;
const APP_LOGO_IMAGE = `${DASHBOARD_ASSETS}/app-logo.png`;

function resolveAvatarPath(avatar, fallback = SYSTEM_ADMIN_AVATAR) {
    if (!avatar || avatar === 'default.png') return fallback;
    if (avatar.startsWith('http://') || avatar.startsWith('https://') || avatar.startsWith('/') || avatar.startsWith('data:')) {
        return avatar;
    }
    return `/uploads/${avatar}`;
}

// Auth Check
const token = localStorage.getItem('adminToken');
const adminUser = JSON.parse(localStorage.getItem('adminUser'));

if (!token && !window.location.pathname.endsWith('index.html')) {
    window.location.href = '/dashboard/index.html';
}

if (token && window.location.pathname.endsWith('index.html')) {
    window.location.href = '/dashboard/dashboard.html';
}

// Set up UI if logged in
document.addEventListener('DOMContentLoaded', () => {
    const profileEl = document.getElementById('adminProfile');
    if (profileEl && adminUser) {
        const profileImage = resolveAvatarPath(adminUser.avatar, SYSTEM_ADMIN_AVATAR);
        profileEl.innerHTML = `
            <div style="display:flex; align-items:center; gap:10px; margin-bottom: 15px;">
                <img src="${profileImage}" onerror="this.src='${SYSTEM_ADMIN_AVATAR}'" style="width:40px; height:40px; border-radius:50%; object-fit:cover;">
                <div>
                    <div style="font-weight:600; font-size:0.9rem">${adminUser.name}</div>
                    <div style="font-size:0.8rem; color:var(--text-muted)">Administrator</div>
                </div>
            </div>
        `;
    }
});

// Logout
function logout() {
    localStorage.removeItem('adminToken');
    localStorage.removeItem('adminUser');
    window.location.href = '/dashboard/index.html';
}

// API Fetch Helper
async function fetchAPI(endpoint, options = {}) {
    const headers = {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`,
        ...options.headers
    };

    const res = await fetch(`${API_URL}${endpoint}`, {
        ...options,
        headers
    });

    if (res.status === 401 || res.status === 403) {
        logout();
        throw new Error('Unauthorized');
    }

    if (!res.ok) {
        const error = await res.json();
        throw new Error(error.message || 'API Error');
    }

    return res.json();
}

// Socket.IO Setup (if we want real-time dashboard stats)
let socket;
if (token && typeof io !== 'undefined') {
    socket = io();
    socket.emit('setup', adminUser._id);

    socket.on('user online', (userId) => {
        // We can hook into this from specific pages
        console.log('User went online:', userId);
    });
}

window.resolveAvatarPath = resolveAvatarPath;
window.SYSTEM_ADMIN_AVATAR = SYSTEM_ADMIN_AVATAR;
window.APP_LOGO_IMAGE = APP_LOGO_IMAGE;
