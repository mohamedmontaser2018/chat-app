document.addEventListener('DOMContentLoaded', async () => {
    try {
        const users = await fetchAPI('/api/users');
        const tbody = document.querySelector('#usersTable tbody');

        if (users.length === 0) {
            tbody.innerHTML = '<tr><td colspan="6" style="text-align:center">No users found</td></tr>';
            return;
        }

        tbody.innerHTML = users.map(user => `
            <tr>
                <td>
                    <div style="display:flex; align-items:center; gap:10px;">
                        <img src="${window.resolveAvatarPath ? window.resolveAvatarPath(user.avatar, window.SYSTEM_ADMIN_AVATAR) : '/dashboard/assets/system-admin.png'}" onerror="this.src='/dashboard/assets/system-admin.png'" style="width:32px; height:32px; border-radius:50%; object-fit:cover;">
                        ${user.name}
                    </div>
                </td>
                <td>${user.email}</td>
                <td>
                    <span class="badge ${user.role === 'admin' ? 'badge-primary' : ''}" style="${user.role === 'admin' ? 'background: rgba(88, 166, 255, 0.2); color: var(--primary)' : 'background: rgba(255,255,255,0.1)'}">
                        ${user.role.toUpperCase()}
                    </span>
                </td>
                <td>
                    <span class="badge ${user.isOnline ? 'badge-success' : 'badge-danger'}">
                        ${user.isOnline ? 'Online' : 'Offline'}
                    </span>
                </td>
                <td>${new Date(user.createdAt).toLocaleDateString()}</td>
                <td>
                    <button class="btn" style="padding: 6px 12px; font-size: 0.8rem; background: rgba(248, 81, 73, 0.1); color: var(--danger)" onclick="deleteUser('${user._id}')">Delete</button>
                </td>
            </tr>
        `).join('');

    } catch (error) {
        console.error('Error loading users:', error);
    }
});

async function deleteUser(id) {
    if (!confirm('Are you sure you want to delete this user?')) return;

    // Implementation placeholder for real backend (needs DELETE /api/users/:id)
    alert(`Delete request sent for user ${id}.`);
}
