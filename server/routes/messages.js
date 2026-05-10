const express = require('express');
const router = express.Router();
const Message = require('../models/Message');
const Room = require('../models/Room');
const Conversation = require('../models/Conversation');
const { protect } = require('../middleware/auth');
const { syncMessage, syncRoom, syncConversation } = require('../services/firestoreSync');

// @GET /api/messages/:type/:id   (type is 'room' or 'conversation')
router.get('/:type/:id', protect, async (req, res) => {
    try {
        const { type, id } = req.params;
        let query = {};

        if (type === 'room') {
            query.room = id;
        } else if (type === 'conversation') {
            query.conversation = id;
        } else {
            return res.status(400).json({ message: 'Invalid type' });
        }

        const messages = await Message.find(query)
            .populate('sender', 'name avatar')
            .sort({ createdAt: 1 });

        res.json(messages);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @POST /api/messages
router.post('/', protect, async (req, res) => {
    try {
        const { content, type, roomId, conversationId } = req.body;

        // Basic validation
        if (!roomId && !conversationId) {
            return res.status(400).json({ message: 'Room ID or Conversation ID is required' });
        }

        const messageData = {
            sender: req.user._id,
            content,
            type: type || 'text',
        };

        if (roomId) messageData.room = roomId;
        if (conversationId) messageData.conversation = conversationId;

        let message = await Message.create(messageData);
        message = await message.populate('sender', 'name avatar');
        await syncMessage(message);

        // Update last message in room or conversation
        if (roomId) {
            const updatedRoom = await Room.findByIdAndUpdate(roomId, { lastMessage: message._id }, { new: true });
            await syncRoom(updatedRoom);
        } else if (conversationId) {
            const updatedConversation = await Conversation.findByIdAndUpdate(conversationId, { lastMessage: message._id }, { new: true });
            await syncConversation(updatedConversation);
        }

        res.status(201).json(message);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @POST /api/messages/:id/read
router.post('/:id/read', protect, async (req, res) => {
    try {
        const message = await Message.findById(req.params.id);
        if (!message) {
            return res.status(404).json({ message: 'Message not found' });
        }

        const alreadyRead = message.readBy.some((entry) => String(entry.user) === String(req.user._id));
        if (!alreadyRead) {
            message.readBy.push({ user: req.user._id, readAt: new Date() });
            await message.save();
        }

        const populated = await Message.findById(message._id).populate('sender', 'name avatar');
        await syncMessage(populated);
        res.json(populated);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

module.exports = router;
