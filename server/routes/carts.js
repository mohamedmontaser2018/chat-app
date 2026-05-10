const express = require('express');
const router = express.Router();
const Cart = require('../models/Cart');
const Product = require('../models/Product');
const { protect } = require('../middleware/auth');
const { syncCart } = require('../services/firestoreSync');

// @GET /api/carts/me
router.get('/me', protect, async (req, res) => {
    try {
        let cart = await Cart.findOne({ user: req.user._id }).populate('items.product');
        if (!cart) {
            cart = await Cart.create({ user: req.user._id, items: [] });
            await syncCart(cart);
        }
        res.json(cart);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @POST /api/carts/items
router.post('/items', protect, async (req, res) => {
    try {
        const { productId, quantity = 1 } = req.body;
        const product = await Product.findById(productId);
        if (!product || !product.isActive) {
            return res.status(404).json({ message: 'Product not found' });
        }

        let cart = await Cart.findOne({ user: req.user._id });
        if (!cart) {
            cart = await Cart.create({ user: req.user._id, items: [] });
        }

        const existingIndex = cart.items.findIndex((item) => String(item.product) === String(productId));
        if (existingIndex !== -1) {
            cart.items[existingIndex].quantity += Number(quantity);
            cart.items[existingIndex].price = product.price;
        } else {
            cart.items.push({
                product: product._id,
                quantity: Number(quantity),
                price: product.price,
            });
        }

        await cart.save();
        const fullCart = await Cart.findById(cart._id).populate('items.product');
        await syncCart(fullCart);
        res.json(fullCart);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

module.exports = router;
