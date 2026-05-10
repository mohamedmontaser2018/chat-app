const express = require('express');
const router = express.Router();
const User = require('../models/User');
const { protect } = require('../middleware/auth');
const { syncUser } = require('../services/firestoreSync');

// @GET /api/users
router.get('/', protect, async (req, res) => {
    try {
        // Exclude the current user from the list
        const users = await User.find({ _id: { $ne: req.user._id } }).select('-password');
        res.json(users);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @PUT /api/users/preferences/theme
router.put('/preferences/theme', protect, async (req, res) => {
    try {
        const { themePreference } = req.body;
        if (!['system', 'light', 'dark'].includes(themePreference)) {
            return res.status(400).json({ message: 'Invalid theme preference' });
        }

        const user = await User.findByIdAndUpdate(
            req.user._id,
            { themePreference },
            { new: true }
        ).select('-password');

        await syncUser(user);
        res.json({
            _id: user._id,
            name: user.name,
            email: user.email,
            avatar: user.avatar,
            role: user.role,
            themePreference: user.themePreference,
        });
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @GET /api/users/:id
router.get('/:id', protect, async (req, res) => {
    try {
        const user = await User.findById(req.params.id).select('-password');
        if (user) {
            res.json(user);
        } else {
            res.status(404).json({ message: 'User not found' });
        }
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

module.exports = router;
