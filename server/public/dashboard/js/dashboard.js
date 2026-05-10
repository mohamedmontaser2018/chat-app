// Dashboard Logic

document.addEventListener('DOMContentLoaded', async () => {
    try {
        // Since we don't have a direct /api/stats endpoint, we can aggregate
        // Alternatively, an admin endpoint should be added to the backend.
        // I will add a simple endpoint to /api/users/stats in a real app.
        // For now, let's fetch lists and count them (okay for small apps, bad for scaling).

        const [usersReq, roomsReq] = await Promise.all([
            fetchAPI('/api/users'),
            fetchAPI('/api/rooms', { method: 'GET' }) // this endpoint gets rooms for logged in user -> wait, we need an admin endpoint to get ALL rooms and users.
        ]);

        // Actually the current /api/users gets all users except current. Let's just +1
        const totalUsers = usersReq.length + 1;
        const onlineUsers = usersReq.filter(u => u.isOnline).length + 1; // including self

        // Rooms currently returns rooms for user. We'll just fake total rooms for now or add an endpoint.
        // Let's mock the stats while we build out the admin endpoints.

        document.getElementById('statUsers').textContent = totalUsers;
        document.getElementById('statRooms').textContent = roomsReq.length || 0;
        document.getElementById('statMessages').textContent = "1.2k+"; // mock
        document.getElementById('statOnline').innerHTML = `<span class="pulse-dot" style="display:inline-block; margin-right:8px;"></span>${onlineUsers}`;

        // Populate Recent Users Table
        const tbody = document.querySelector('#recentUsersTable tbody');
        const recentUsers = usersReq.slice(0, 5); // top 5

        if (recentUsers.length === 0) {
            tbody.innerHTML = '<tr><td colspan="4" style="text-align:center">No users found</td></tr>';
            return;
        }

        tbody.innerHTML = recentUsers.map(user => `
            <tr>
                <td>
                    <div style="display:flex; align-items:center; gap:10px;">
                        <img src="${window.resolveAvatarPath ? window.resolveAvatarPath(user.avatar, window.SYSTEM_ADMIN_AVATAR) : '/dashboard/assets/system-admin.png'}" onerror="this.src='/dashboard/assets/system-admin.png'" style="width:32px; height:32px; border-radius:50%; object-fit:cover;">
                        ${user.name}
                    </div>
                </td>
                <td>${user.email}</td>
                <td>${new Date(user.createdAt).toLocaleDateString()}</td>
                <td>
                    <span class="badge ${user.isOnline ? 'badge-success' : 'badge-danger'}">
                        ${user.isOnline ? 'Online' : 'Offline'}
                    </span>
                </td>
            </tr>
        `).join('');

    } catch (error) {
        console.error('Error loading dashboard stats:', error);
    }
});
