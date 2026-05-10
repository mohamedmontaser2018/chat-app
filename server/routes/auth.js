const express = require('express');
const router = express.Router();
const User = require('../models/User');
const { generateToken } = require('../utils/jwt');
const { protect } = require('../middleware/auth');
const { syncUser } = require('../services/firestoreSync');

// @POST /api/auth/register
router.post('/register', async (req, res) => {
    try {
        const { name, email, password } = req.body;

        const userExists = await User.findOne({ email });
        if (userExists) {
            return res.status(400).json({ message: 'User already exists' });
        }

        const user = await User.create({ name, email, password });
        await syncUser(user);

        if (user) {
            res.status(201).json({
                _id: user._id,
                name: user.name,
                email: user.email,
                avatar: user.avatar,
                role: user.role,
                themePreference: user.themePreference,
                token: generateToken(user._id)
            });
        }
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @POST /api/auth/login
router.post('/login', async (req, res) => {
    try {
        const { email, password } = req.body;

        const user = await User.findOne({ email }).select('+password');

        if (user && (await user.matchPassword(password))) {
            res.json({
                _id: user._id,
                name: user.name,
                email: user.email,
                avatar: user.avatar,
                role: user.role,
                themePreference: user.themePreference,
                token: generateToken(user._id)
            });
        } else {
            res.status(401).json({ message: 'Invalid email or password' });
        }
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @GET /api/auth/me
router.get('/me', protect, async (req, res) => {
    res.json(req.user);
});

// @POST /api/auth/facebook
router.post('/facebook', async (req, res) => {
    try {
        const { accessToken } = req.body;
        if (!accessToken) {
            return res.status(400).json({ message: 'Access token required' });
        }

        // Mocking the Graph API verification dynamically so the app doesn't crash without real keys during dev
        let fbData = {
            id: 'mock_fb_id_' + Math.floor(Math.random() * 100000),
            name: 'Facebook User',
            email: 'facebook_user@example.com'
        };

        // Real production flow would be:
        // const fbRes = await fetch(`https://graph.facebook.com/me?fields=id,name,email&access_token=\${accessToken}`);
        // fbData = await fbRes.json();

        const { id, name, email } = fbData;

        let user = await User.findOne({ email });

        if (!user) {
            // Create user with a dummy secure password for OAuth accounts
            user = await User.create({
                name,
                email,
                password: Math.random().toString(36).slice(-8) + id
            });
        }
        await syncUser(user);

        res.json({
            _id: user._id,
            name: user.name,
            email: user.email,
            avatar: user.avatar,
            role: user.role,
            themePreference: user.themePreference,
            token: generateToken(user._id)
        });
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

module.exports = router;
