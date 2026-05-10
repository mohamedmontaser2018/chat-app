let currentRoomId = null;

document.addEventListener('DOMContentLoaded', async () => {
    try {
        const rooms = await fetchAPI('/api/rooms');
        const roomsList = document.getElementById('roomsList');

        const urlParams = new URLSearchParams(window.location.search);
        const preselectRoom = urlParams.get('room');

        if (rooms.length === 0) {
            roomsList.innerHTML = '<div style="padding:20px; text-align:center;">No rooms available</div>';
            return;
        }

        roomsList.innerHTML = rooms.map(room => `
            <div class="room-item ${room._id === preselectRoom ? 'active' : ''}" onclick="selectRoom('${room._id}', '${room.name}')" id="room-${room._id}">
                <div style="font-weight:600">${room.name}</div>
                <div style="font-size:0.8rem; color:var(--text-muted)">${room.members?.length || 0} members</div>
            </div>
        `).join('');

        if (preselectRoom) {
            const preselectData = rooms.find(r => r._id === preselectRoom);
            if (preselectData) {
                selectRoom(preselectRoom, preselectData.name);
            }
        }

    } catch (error) {
        console.error('Error loading rooms for messages:', error);
    }
});

async function selectRoom(roomId, roomName) {
    currentRoomId = roomId;

    // Update active class
    document.querySelectorAll('.room-item').forEach(el => el.classList.remove('active'));
    document.getElementById(`room-${roomId}`).classList.add('active');

    document.getElementById('chatHeader').innerHTML = `
        Monitoring: <span style="color:var(--primary)">${roomName}</span>
        <span class="badge badge-success" style="float:right; display:flex; align-items:center; gap:6px;">
            <span class="pulse-dot" style="width:8px; height:8px;"></span> Live
        </span>
    `;

    // Fetch messages
    try {
        const messages = await fetchAPI(`/api/messages/room/${roomId}`);
        const msgList = document.getElementById('messagesList');

        if (messages.length === 0) {
            msgList.innerHTML = '<div style="text-align:center; color:var(--text-muted); margin-top:20px;">No messages in this room yet.</div>';
        } else {
            msgList.innerHTML = messages.map(msg => createMessageHtml(msg)).join('');
            msgList.scrollTop = msgList.scrollHeight;
        }

        // Join socket room for live monitoring
        if (socket) {
            socket.emit('join chat', roomId);
        }
    } catch (error) {
        console.error('Error fetching messages:', error);
    }
}

function createMessageHtml(msg) {
    const senderName = msg.sender?.name || 'Unknown User';
    const isImage = msg.type === 'image';
    const contentHtml = isImage ?
        `<img src="${msg.content}" style="max-width:200px; border-radius:8px; margin-top:8px;">` :
        `<div>${msg.content}</div>`;

    return `
        <div class="msg-bubble" id="msg-${msg._id}">
            <button class="delete-btn" onclick="deleteMessage('${msg._id}')" title="Delete Message">✕</button>
            <div class="msg-sender">${senderName}</div>
            <div class="msg-content">${contentHtml}</div>
            <div class="msg-time">${new Date(msg.createdAt).toLocaleString()}</div>
        </div>
    `;
}

function deleteMessage(msgId) {
    if (!confirm('Are you sure you want to delete this message?')) return;

    // In real implementation you'd call DELETE /api/messages/:id
    // and emit a socket event to remove it from clients
    document.getElementById(`msg-${msgId}`).remove();
    alert('Message deleted (Mock)');
}

// Listen for live messages on this room
if (typeof socket !== 'undefined') {
    socket.on('message received', (newMessage) => {
        if (!currentRoomId || newMessage.room !== currentRoomId) return;

        const msgList = document.getElementById('messagesList');

        // Remove empty state message if it exists
        if (msgList.innerHTML.includes('No messages')) {
            msgList.innerHTML = '';
        }

        msgList.insertAdjacentHTML('beforeend', createMessageHtml(newMessage));
        msgList.scrollTop = msgList.scrollHeight;
    });
}
