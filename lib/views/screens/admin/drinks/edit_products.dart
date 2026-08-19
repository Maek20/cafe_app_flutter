import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/api_service_products.dart';

class EditProducts extends ConsumerStatefulWidget {
  final Map<String, dynamic> product;

  const EditProducts({super.key, required this.product});

  @override
  ConsumerState<EditProducts> createState() => _EditProductsState();
}

class _EditProductsState extends ConsumerState<EditProducts> {
  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController desController;
  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.product["name"]);
    priceController = TextEditingController(
      text: widget.product["price"].toString(),
    );
    desController = TextEditingController(text: widget.product['description']);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Edit Product",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: "Product Name",
              labelStyle: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: Colors.teal,
              ),
            ),
          ),
          TextField(
            controller: priceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Price",
              labelStyle: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: Colors.red,
              ),
            ),
          ),
          TextField(
            controller: desController,
            decoration: const InputDecoration(
              labelText: "Description",
              labelStyle: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: Colors.teal,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              await ref.read(fetchProductsData.notifier).updateProduct(
                widget.product["id"],
                {
                  "name": nameController.text,
                  "cate_id": widget.product["cate_id"],
                  "price": double.parse(priceController.text),
                  "description": desController.text,
                  // "disable": widget.product["disable"],
                },
              );
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.green,
                    content: Text(
                      "Drink update success",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                );
              }
            },

            child: const Text(
              "Update",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    desController.dispose();
    super.dispose();
  }
}
