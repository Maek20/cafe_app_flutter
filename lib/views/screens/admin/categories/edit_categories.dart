import 'package:cafe_app/services/api_service_categories.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditCategories extends ConsumerStatefulWidget {
  final Map<String, dynamic> category;
  const EditCategories({super.key, required this.category});

  @override
  ConsumerState<EditCategories> createState() => _EditCategoriesState();
}

class _EditCategoriesState extends ConsumerState<EditCategories> {
  late TextEditingController nameController;
  late TextEditingController desController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.category["name"]);
    desController = TextEditingController(text: widget.category["description"]);
  }

  @override
  void dispose() {
    nameController.dispose();
    desController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Edit Category",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: "Category Name",
              labelStyle: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: Colors.teal,
              ),
            ),
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 25),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              await ref.read(categoryProvider.notifier).updateCategories(
                widget.category["id"],
                {
                  "name": nameController.text,
                  "description": desController.text,
                },
              );
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.green,
                    content: Text(
                      "Category update success",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                );
              }
            },
            child: Text(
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
}
