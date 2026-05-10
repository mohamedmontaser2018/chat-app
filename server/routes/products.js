const express = require('express');
const router = express.Router();
const Product = require('../models/Product');
const { protect } = require('../middleware/auth');
const { admin } = require('../middleware/admin');
const { syncProduct } = require('../services/firestoreSync');

// @GET /api/products
router.get('/', async (req, res) => {
    try {
        const products = await Product.find({ isActive: true }).sort({ createdAt: -1 });
        res.json(products);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @POST /api/products (admin)
router.post('/', protect, admin, async (req, res) => {
    try {
        const { name, description, image, price, currency, stock } = req.body;
        const product = await Product.create({
            name,
            description,
            image,
            price,
            currency: currency || 'USD',
            stock: stock ?? 0,
            createdBy: req.user._id,
        });
        await syncProduct(product);
        res.status(201).json(product);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

module.exports = router;
