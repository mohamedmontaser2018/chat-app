const { Server } = require('socket.io');
const User = require('../models/User');

module.exports = (server) => {
    const io = new Server(server, {
        cors: {
            origin: "*",
            methods: ["GET", "POST"]
        }
    });

    io.on('connection', (socket) => {
        console.log(`User connected to socket: ${socket.id}`);

        socket.on('setup', async (userId) => {
            if (userId) {
                socket.userId = userId;
                socket.join(userId);
                socket.emit('connected');

                // Mark user as online
                await User.findByIdAndUpdate(userId, { isOnline: true });
                socket.broadcast.emit('user online', userId);
            }
        });

        socket.on('join chat', (room) => {
            socket.join(room);
            console.log(`User Joined Room: ${room}`);
        });

        socket.on('typing', (data) => {
            const { room, user } = data;
            socket.to(room).emit('typing', user);
        });

        socket.on('stop typing', (room) => socket.to(room).emit('stop typing'));

        socket.on('new message', (newMessageRecieved) => {
            var chatRoom = newMessageRecieved.room || newMessageRecieved.conversation;

            if (!chatRoom) return console.log('chatRoom not defined');

            // Send to everyone in the room except the sender
            socket.to(chatRoom).emit('message received', newMessageRecieved);
        });

        socket.on('message read', (data) => {
            const chatRoom = data.room || data.conversation;
            if (!chatRoom) return;
            socket.to(chatRoom).emit('message read', data);
        });

        socket.on('disconnect', async () => {
            console.log(`User disconnected: ${socket.id}`);
            if (socket.userId) {
                await User.findByIdAndUpdate(socket.userId, {
                    isOnline: false,
                    lastSeen: new Date(),
                });
                socket.broadcast.emit('user offline', socket.userId);
            }
        });
    });

    return io;
};
