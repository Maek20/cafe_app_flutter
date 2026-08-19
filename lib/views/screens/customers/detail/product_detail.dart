import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../provider/cart_provider.dart';

class ProductDetail extends ConsumerStatefulWidget {
  final String name;
  final String image;
  final double price;
  final String description;
  final int productId;

  const ProductDetail({
    super.key,
    required this.name,
    required this.image,
    required this.price,
    required this.description,
    required this.productId,
  });

  @override
  ConsumerState<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends ConsumerState<ProductDetail> {
  int quantity = 1;

  // Available sizes
  final List<String> sizes = ["Small", "Medium", "Large"];
  double get selectedPrice {
    switch (selectedSize) {
      case "Medium":
        return widget.price + 0.20;

      case "Large":
        return widget.price + 0.35;

      case "Small":
      default:
        return widget.price;
    }
  }

  String selectedSize = "Small";
  String selectedQty = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8E8CC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF8E8CC),
        elevation: 0,
        title: Text(
          "Detail Drink",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,

        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFFF8E8CC),
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(17),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(widget.image, width: 300, height: 300),
                ),
              ),

              const SizedBox(height: 15),

              Text(
                widget.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                "\$${selectedPrice.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                "Size",
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: sizes.map((size) {
                  final isSelected = selectedSize == size;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedSize = size;
                          });
                        },
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF6B2D34)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey),
                          ),
                          child: Center(
                            child: Text(
                              size,
                              style: GoogleFonts.poppins(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 18),

              Text(
                "Details:",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Color(0xFF6B2D34),
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                widget.description,
                style: GoogleFonts.poppins(fontSize: 15, height: 1.5),
              ),

              const SizedBox(height: 50),

              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (quantity > 1) {
                        setState(() {
                          quantity--;
                          selectedQty = "minus";
                        });
                      }
                    },
                    icon: Icon(
                      Icons.remove_circle_outline,
                      color: selectedQty == "minus" ? Colors.red : Colors.black,
                      size: 30,
                    ),
                  ),

                  Text(
                    quantity.toString(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        quantity++;
                        selectedQty = "plus";
                      });
                    },
                    icon: Icon(
                      Icons.add_circle_outline,
                      color: selectedQty == "plus" ? Colors.red : Colors.black,
                      size: 30,
                    ),
                  ),

                  const Spacer(),

                  SizedBox(
                    width: 170,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        final product = {
                          "id": widget.productId,
                          "name": widget.name,
                          "image": widget.image,
                          "price": selectedPrice,
                          "description": widget.description,
                          "size": selectedSize,
                        };

                        final cartNotifier = ref.read(cartProvider.notifier);

                        for (int i = 0; i < quantity; i++) {
                          cartNotifier.addToCart(product);
                        }

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            duration: Duration(seconds: 2),
                            backgroundColor: const Color(0xFF6B2D34),
                            content: Text(
                              "${widget.name} added to cart",
                              style: GoogleFonts.poppins(
                                fontSize: 17,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );

                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B2D34),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            color: Colors.white,
                          ),
                          Text(
                            "Add to cart",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
