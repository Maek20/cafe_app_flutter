// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../provider/cart_provider.dart';
import '../../../../services/payment_service.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final PaymentService paymentService = PaymentService();

  bool isLoading = false;
  String selectedColor = "";

  // CHECKOUT

  Future<void> checkout() async {
    final cartNotifier = ref.read(cartProvider.notifier);

    final cart = ref.read(cartProvider);

    if (cart.isEmpty) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Convert cart to API items
      final items = cartNotifier.checkoutItems;

      print('Checkout items: $items');

      // PAYMENT

      final orderId = await paymentService.checkout(
        address: 'Phnom Penh',
        phone: '012345678',
        items: items,
      );

      print('SUCCESS ORDER ID: $orderId');

      // PAYMENT SUCCESS

      cartNotifier.clearCart();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Payment successful!',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      print('Checkout failed: $e');

      // PAYMENT CANCELLED

      if (e.toString().contains('PAYMENT_CANCELLED')) {
        // Don't clear cart

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              'Payment cancelled.',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        );

        return;
      }

      // OTHER ERROR

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Checkout failed: $e'),
        ),
      );
    }
    // STOP LOADING
    finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,

        statusBarIconBrightness: Brightness.dark,
      ),
    );

    final cart = ref.watch(cartProvider);

    final cartNotifier = ref.read(cartProvider.notifier);

    final total = cartNotifier.totalPrice;

    return Scaffold(
      backgroundColor: const Color(0xFFF8E8CC),

      body: cart.isEmpty
          // EMPTY CART
          ? const Center(
              child: Text(
                'Your cart is empty',

                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            )
          // CART
          : Column(
              children: [
                const SizedBox(height: 60),

                // PRODUCTS
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),

                    itemCount: cart.length,

                    itemBuilder: (context, index) {
                      final item = cart[index];

                      final product = item.products;

                      return Container(
                        width: double.infinity,

                        margin: const EdgeInsets.only(bottom: 20),

                        decoration: BoxDecoration(
                          color: Colors.white,

                          borderRadius: BorderRadius.circular(15),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade500,

                              offset: const Offset(0, 5),

                              blurRadius: 5,
                            ),
                          ],
                        ),

                        child: Padding(
                          padding: const EdgeInsets.all(12),

                          child: Row(
                            children: [
                              // PRODUCT IMAGE
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),

                                child: Image.asset(
                                  product['image'],

                                  width: 100,

                                  height: 100,
                                ),
                              ),

                              const SizedBox(width: 12),

                              // PRODUCT INFO
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      product['name'].toString(),

                                      style: const TextStyle(
                                        fontSize: 18,

                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                      '\$${double.tryParse(product['price'].toString())?.toStringAsFixed(2) ?? '0.00'}',

                                      style: const TextStyle(
                                        color: Color(0xFF6B2D34),

                                        fontWeight: FontWeight.bold,

                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      "Size: ${product['size'] ?? 'S'}",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // QUANTITY
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            cartNotifier.decreaseQuantity(
                                              product['id'],product['size']
                                            );
                                            setState(() {
                                              selectedColor = 'minus';
                                            });
                                          },

                                          icon: Icon(
                                            Icons.remove_circle,

                                            color: selectedColor == "minus"
                                                ? Colors.redAccent
                                                : Color(0xFF6B2D34),
                                          ),
                                        ),

                                        Text(
                                          '${item.qty}',

                                          style: const TextStyle(
                                            fontSize: 17,

                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        IconButton(
                                          onPressed: () {
                                            cartNotifier.increaseQuantity(
                                              product['id'],product['size']
                                            );
                                            setState(() {
                                              selectedColor = "plus";
                                            });
                                          },

                                          icon: Icon(
                                            Icons.add_circle,

                                            color: selectedColor == "plus"
                                                ? Colors.redAccent
                                                : Color(0xFF6B2D34),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // TOTAL + DELETE
                              Column(
                                children: [
                                  Text(
                                    '\$${item.total.toStringAsFixed(2)}',

                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,

                                      fontSize: 20,
                                    ),
                                  ),

                                  IconButton(
                                    onPressed: () {
                                      cartNotifier.removeFromCart(
                                        product['id'],product['size']
                                      );
                                    },

                                    icon: const Icon(
                                      Icons.delete,

                                      color: Color(0xFF6B2D34),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // =================================================
                // TOTAL
                // =================================================
                Padding(
                  padding: const EdgeInsets.all(12),

                  child: Container(
                    padding: const EdgeInsets.all(20),

                    decoration: const BoxDecoration(
                      color: Colors.white70,

                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(25),

                        bottomRight: Radius.circular(25),
                      ),
                    ),

                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        const Text(
                          'Total',

                          style: TextStyle(
                            fontSize: 22,

                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          '\$${total.toStringAsFixed(2)}',

                          style: const TextStyle(
                            fontSize: 22,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // =================================================
                // CHECKOUT BUTTON
                // =================================================
                Padding(
                  padding: const EdgeInsets.only(
                    left: 15,
                    right: 15,
                    bottom: 15,
                  ),

                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B2D34),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),

                      minimumSize: const Size(double.infinity, 50),
                    ),

                    onPressed: isLoading ? null : checkout,

                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,

                            child: CircularProgressIndicator(
                              color: Colors.white,

                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Checkout',

                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,

                              fontSize: 18,

                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
