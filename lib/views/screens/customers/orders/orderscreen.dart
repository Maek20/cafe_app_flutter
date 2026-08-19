import 'package:cafe_app/models/products.dart';
import 'package:cafe_app/services/product_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/order_model.dart';
import '../../../../services/order_service.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final OrderService orderService = OrderService();
  final ProductService productService = ProductService();

  List<OrderModel> orders = [];
  List<ProductModel> products = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Load orders + products
  Future<void> loadData() async {
    try {
      final results = await Future.wait([
        orderService.getOrders(),
        productService.getProducts(),
      ]);

      if (!mounted) return;

      setState(() {
        orders = results[0] as List<OrderModel>;
        products = results[1] as List<ProductModel>;
        isLoading = false;
      });
    } catch (e) {
      print('Load data error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load orders', style: GoogleFonts.poppins()),
        ),
      );
    }
  }

  Future<void> loadOrders() async {
    try {
      final result = await orderService.getOrders();

      if (!mounted) return;

      setState(() {
        orders = result;
      });
    } catch (e) {
      print('Load orders error: $e');
    }
  }

  // Find product name using product ID
  String getProductName(int productId) {
    for (final product in products) {
      if (product.id == productId) {
        return product.name;
      }
    }

    return 'Unknown Product';
  }

  Future<void> deleteOrder(int orderId) async {
    try {
      await orderService.deleteOrder(orderId);

      if (!mounted) return;

      setState(() {
        orders.removeWhere((order) => order.id == orderId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Order deleted successfully',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );
    } catch (e) {
      print('Delete order error: $e');

      if (!mounted) return;

      await loadOrders();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to delete order')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8E8CC),

      appBar: AppBar(
        centerTitle: true,

        title: const Text(
          'Orders History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        backgroundColor: const Color(0xFFF8E8CC),

        elevation: 0,

        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFFF8E8CC),
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
          ? const Center(
              child: Text('No orders yet', style: TextStyle(fontSize: 18)),
            )
          : RefreshIndicator(
              onRefresh: loadData,

              child: ListView.builder(
                padding: const EdgeInsets.all(16),

                itemCount: orders.length,

                itemBuilder: (context, index) {
                  final order = orders[index];

                  return Dismissible(
                    key: ValueKey(order.id),

                    direction: DismissDirection.endToStart,

                    background: Container(
                      margin: const EdgeInsets.only(bottom: 16),

                      padding: const EdgeInsets.only(right: 20),

                      alignment: Alignment.centerRight,

                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(15),
                      ),

                      child: const Icon(
                        Icons.delete,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),

                    confirmDismiss: (direction) async {
                      return await showDialog<bool>(
                        context: context,

                        builder: (context) {
                          return AlertDialog(
                            title: const Text('Delete Order'),

                            content: Text(
                              'Are you sure you want to delete Order #${order.id}?',
                            ),

                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context, false);
                                },

                                child: const Text('Cancel'),
                              ),

                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context, true);
                                },

                                child: const Text(
                                  'Delete',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },

                    onDismissed: (direction) async {
                      await deleteOrder(order.id);
                    },

                    child: OrderCard(
                      order: order,
                      getProductName: getProductName,
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final String Function(int productId) getProductName;

  const OrderCard({
    super.key,
    required this.order,
    required this.getProductName,
  });

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;

      case 'done':
        return Colors.green;

      case 'cancelled':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = getStatusColor(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),

        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Text(
                'Order #${order.id}',

                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),

              Text(
                '${order.items.length} items',

                style: GoogleFonts.poppins(
                  color: Colors.green.shade600,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(order.createdAt, style: TextStyle(color: Colors.grey.shade600)),

          const SizedBox(height: 15),

          const Divider(),

          const SizedBox(height: 10),

          // ============================================
          // PRODUCTS
          // ============================================
          if (order.items.isEmpty)
            Text('No products', style: TextStyle(color: Colors.grey.shade600))
          else
            Column(
              children: order.items.map((item) {
                return Row(
                  children: [
                    Expanded(
                      child: Text(
                        getProductName(item.productId),
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF6B2D34),
                        ),
                      ),
                    ),

                    Text(
                      'x${item.quantity}',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(width: 15),

                    Text(
                      '\$${item.amount}',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),

          const Divider(),

          const SizedBox(height: 10),

          // ============================================
          // TOTAL + STATUS
          // ============================================
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                order.status.toUpperCase(),

                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
