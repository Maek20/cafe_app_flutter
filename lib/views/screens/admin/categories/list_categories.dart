import 'package:cafe_app/services/api_service_categories.dart';
import 'package:cafe_app/views/screens/admin/categories/add_categories.dart';
import 'package:cafe_app/views/screens/admin/categories/edit_categories.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ListCategories extends ConsumerWidget {
  const ListCategories({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(categoryProvider);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    return Scaffold(
      backgroundColor: Color(0xFFF8E8CC),
      appBar: AppBar(
        backgroundColor: Color(0xFFF8E8CC),

        systemOverlayStyle: SystemUiOverlayStyle.dark,
        centerTitle: true,
        title: Text("List Categories"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AddCategories()),
              );
            },
            icon: Icon(Iconsax.add_square, color: Colors.green),
          ),
        ],
      ),
      body: category.when(
        data: (data) => ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final cate = data[index];
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: Card(
                    elevation: 5,
                    surfaceTintColor: Colors.white,
                    shadowColor: Colors.grey,
                    child: ListTile(
                      leading: Text(
                        cate["name"],
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return Dialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      width: 400,
                                      height: 400,
                                      child: EditCategories(category: cate),
                                    ),
                                  );
                                },
                              );
                            },
                            icon: Icon(Iconsax.edit_2_copy),
                            color: Colors.blueAccent,
                          ),
                          IconButton(
                            icon: const Icon(
                              Iconsax.trash_copy,
                              color: Colors.red,
                            ),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text("Delete Category"),
                                  content: Text(
                                    'Are you sure you want to delete this ${cate["name"]}?',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text(
                                        "Cancel",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text(
                                        "Delete",
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                final res = await ref
                                    .read(categoryProvider.notifier)
                                    .deleteCategories(cate["id"]);

                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      res["message"] ??
                                          "this category are using",
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    backgroundColor: res["success"] == true
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        error: (err, _) => Text("$err"),
        loading: () => Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
