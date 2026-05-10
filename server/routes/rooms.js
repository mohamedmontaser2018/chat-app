const express = require('express');
const router = express.Router();
const Room = require('../models/Room');
const { protect } = require('../middleware/auth');
const { syncRoom } = require('../services/firestoreSync');

// @GET /api/rooms
router.get('/', protect, async (req, res) => {
    try {
        const rooms = await Room.find({ members: req.user._id })
            .populate('admin', 'name avatar')
            .populate('lastMessage')
            .sort({ updatedAt: -1 });
        res.json(rooms);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @POST /api/rooms
router.post('/', protect, async (req, res) => {
    try {
        const { name, description, avatar, memberIds } = req.body;

        // Include creator in members
        const members = memberIds ? [...memberIds, req.user._id] : [req.user._id];

        const room = await Room.create({
            name,
            description,
            avatar,
            admin: req.user._id,
            members
        });
        await syncRoom(room);

        res.status(201).json(room);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @GET /api/rooms/:id
router.get('/:id', protect, async (req, res) => {
    try {
        const room = await Room.findById(req.params.id)
            .populate('members', 'name avatar isOnline lastSeen')
            .populate('admin', 'name avatar');

        if (!room) {
            return res.status(404).json({ message: 'Room not found' });
        }
        res.json(room);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

module.exports = router;
