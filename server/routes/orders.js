const express = require('express');
const router = express.Router();
const Cart = require('../models/Cart');
const Order = require('../models/Order');
const { protect } = require('../middleware/auth');
const { syncOrder, syncCart } = require('../services/firestoreSync');

// @GET /api/orders
router.get('/', protect, async (req, res) => {
    try {
        const orders = await Order.find({ user: req.user._id })
            .populate('items.product')
            .sort({ createdAt: -1 });
        res.json(orders);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

// @POST /api/orders/checkout
router.post('/checkout', protect, async (req, res) => {
    try {
        const { shippingAddress = '', paymentMethod = 'cash' } = req.body;
        const cart = await Cart.findOne({ user: req.user._id }).populate('items.product');

        if (!cart || cart.items.length === 0) {
            return res.status(400).json({ message: 'Cart is empty' });
        }

        const items = cart.items.map((item) => ({
            product: item.product._id,
            quantity: item.quantity,
            price: item.price,
        }));

        const totalAmount = items.reduce((sum, item) => sum + (item.price * item.quantity), 0);

        const order = await Order.create({
            user: req.user._id,
            items,
            totalAmount,
            currency: 'USD',
            status: paymentMethod === 'cash' ? 'pending' : 'paid',
            shippingAddress,
            paymentMethod,
        });

        cart.items = [];
        await cart.save();

        const fullOrder = await Order.findById(order._id).populate('items.product');
        await syncOrder(fullOrder);
        await syncCart(cart);
        res.status(201).json(fullOrder);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
});

module.exports = router;
