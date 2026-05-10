import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';

class ProductsTab extends StatefulWidget {
  const ProductsTab({super.key});

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chat = Provider.of<ChatProvider>(context, listen: false);
      chat.fetchProducts();
      chat.fetchCart();
      chat.fetchOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        final cartItems = (chat.cart?['items'] as List?) ?? [];
        final cartTotal = cartItems.fold<double>(0, (sum, item) {
          final price = (item['price'] as num?)?.toDouble() ?? 0;
          final qty = (item['quantity'] as num?)?.toDouble() ?? 1;
          return sum + (price * qty);
        });

        return Column(
          children: [
            if (cartItems.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Cart: ${cartItems.length} item(s)  |  \$${cartTotal.toStringAsFixed(2)}',
                      ),
                    ),
                    TextButton(
                      onPressed: () async => chat.checkout(
                        shippingAddress: 'Default address',
                      ),
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: chat.isLoading && chat.products.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () async {
                        await chat.fetchProducts();
                        await chat.fetchCart();
                      },
                      child: ListView.builder(
                        itemCount: chat.products.length,
                        itemBuilder: (context, index) {
                          final product = chat.products[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: ListTile(
                              title: Text(
                                product['name'] ?? 'Unnamed product',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${product['description'] ?? ''}\n\$${(product['price'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                              ),
                              isThreeLine: true,
                              trailing: IconButton(
                                icon: const Icon(Icons.add_shopping_cart),
                                onPressed: () => chat.addToCart(product['_id']),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
