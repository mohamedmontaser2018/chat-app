const express = require('express');
const router = express.Router();
const Conversation = require('../models/Conversation');
const { protect } = require('../middleware/auth');
const { syncConversation } = require('../services/firestoreSync');

// @GET /api/conversations
router.get('/', protect, async (req, res) => {
    try {
        const conversations = await Conversation.find({
            participants: { $in: [req.user._id] }
        })
            .populate('participants', 'name avatar isOnline lastSeen')
            .populate('lastMessage')
            .sort({ updatedAt: -1 });

        res.json(conversations);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @POST /api/conversations
router.post('/', protect, async (req, res) => {
    try {
        const { targetUserId } = req.body;

        // Check if conversation already exists
        let conversation = await Conversation.findOne({
            participants: { $all: [req.user._id, targetUserId] }
        });

        if (conversation) {
            await syncConversation(conversation);
            return res.status(200).json(conversation);
        }

        // Create new conversation
        conversation = await Conversation.create({
            participants: [req.user._id, targetUserId]
        });
        await syncConversation(conversation);

        const fullConv = await Conversation.findById(conversation._id).populate('participants', 'name avatar isOnline');
        await syncConversation(fullConv);
        res.status(201).json(fullConv);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

module.exports = router;
