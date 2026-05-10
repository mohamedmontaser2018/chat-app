document.addEventListener('DOMContentLoaded', async () => {
    try {
        const rooms = await fetchAPI('/api/rooms');
        const tbody = document.querySelector('#roomsTable tbody');

        if (rooms.length === 0) {
            tbody.innerHTML = '<tr><td colspan="5" style="text-align:center">No rooms found</td></tr>';
            return;
        }

        tbody.innerHTML = rooms.map(room => `
            <tr>
                <td>
                    <div style="display:flex; align-items:center; gap:10px;">
                        <img src="${window.resolveAvatarPath ? window.resolveAvatarPath(room.avatar, window.APP_LOGO_IMAGE || '/dashboard/assets/app-logo.png') : '/dashboard/assets/app-logo.png'}" onerror="this.src='/dashboard/assets/app-logo.png'" style="width:32px; height:32px; border-radius:8px; object-fit:cover;">
                        ${room.name}
                    </div>
                </td>
                <td>${room.admin?.name || 'Unknown'}</td>
                <td>${room.members?.length || 0}</td>
                <td>${new Date(room.createdAt).toLocaleDateString()}</td>
                <td>
                    <button class="btn" style="padding: 6px 12px; font-size: 0.8rem; background: rgba(248, 81, 73, 0.1); color: var(--danger)" onclick="deleteRoom('${room._id}')">Delete</button>
                    <a href="/dashboard/messages.html?room=${room._id}" class="btn" style="padding: 6px 12px; font-size: 0.8rem; background: rgba(88, 166, 255, 0.1); color: var(--primary)">View</a>
                </td>
            </tr>
        `).join('');

    } catch (error) {
        console.error('Error loading rooms:', error);
    }
});

function deleteRoom(id) {
    if (!confirm('Delete this room and all its messages?')) return;
    alert('Mock implementation: Delete ' + id);
}
