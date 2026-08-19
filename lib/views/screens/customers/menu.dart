import 'package:cafe_app/services/api_service_categories.dart';
import 'package:cafe_app/services/api_service_products.dart';
import 'package:cafe_app/services/authservice.dart';
import 'package:cafe_app/views/screens/customers/detail/product_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  String searchText = "";
  dynamic selectedCategoryId;

  final List<String> imagesCategories = [
    "assets/images/categories/ice_latte.png",
    "assets/images/categories/cappuccino.png",
    "assets/images/categories/tea.png",
    "assets/images/categories/matcha.png",
  ];

  final List<String> imgDrinks = [
    "assets/images/drinks/iced_latte.png",
    "assets/images/drinks/ice_americano.png",
    "assets/images/drinks/espresso.png",
    "assets/images/drinks/cappuccino.png",
    "assets/images/drinks/latte.png",
    "assets/images/drinks/red_tea.jpg",
    "assets/images/drinks/milk_tea.jpg",
    "assets/images/drinks/matcha_straw.png",
  ];

  String name = "";
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadName();
    searchController.addListener(() {
      setState(() {
        searchText = searchController.text.toLowerCase();
      });
    });
  }

  Future<void> loadName() async {
    final user = await AuthService.index();
    if (user != null && mounted) {
      setState(() {
        name = user["user"]["name"];
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoryProvider);
    final products = ref.watch(fetchProductsData);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8E8CC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(17.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.asset(
                      "assets/images/cus.png",
                      width: 55,
                      height: 55,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Welcome", style: GoogleFonts.poppins(fontSize: 16)),
                      Text(
                        name,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: IconButton(
                      onPressed: () {},
                      icon: const Icon(Iconsax.notification_copy),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 23),
              TextField(
                controller: searchController,
                style: const TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  hintText: "Search",
                  hintStyle: GoogleFonts.poppins(color: Colors.black),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search, color: Colors.black),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 23),

              //CATEGORY & SEE ALL
              Row(
                children: [
                  Text(
                    "Category",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  // GestureDetector(
                  //   onTap: () {
                  //     setState(() {
                  //       selectedCategoryId = null; // Clear filter
                  //     });
                  //   },
                  //   child: Text(
                  //     "See all",
                  //     style: GoogleFonts.poppins(
                  //       fontSize: 16,
                  //       fontWeight: FontWeight.w500,
                  //       color: selectedCategoryId == null
                  //           ? const Color(0xFF6B2D34)
                  //           : Colors.black,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 17),

              // --- CATEGORY LIST ---
              SizedBox(
                height: 120,
                child: categories.when(
                  data: (data) {
                    final List categoryList = data;
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categoryList.length,
                      itemBuilder: (context, index) {
                        final cate = data[index];

                        // Category primary key
                        final cateId = cate["id"];

                        final isSelected =
                            selectedCategoryId?.toString() == cateId.toString();

                        return Padding(
                          padding: const EdgeInsets.only(right: 11),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  // Click again = show all
                                  selectedCategoryId = null;
                                } else {
                                  // Select category
                                  selectedCategoryId = cateId;
                                }
                              });

                              print("Selected category: ${cate["name"]}");
                              print(
                                "Selected category ID: $selectedCategoryId",
                              );
                            },
                            child: Container(
                              width: 95,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF6B2D34)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.grey.shade400),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    imagesCategories[index %
                                        imagesCategories.length],
                                    width: 70,
                                    height: 70,
                                    fit: BoxFit.contain,
                                  ),

                                  const SizedBox(height: 10),

                                  Text(
                                    cate["name"].toString(),
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text(err.toString()),
                ),
              ),
              const SizedBox(height: 20),

              //drink
              Row(
                children: [
                  Text(
                    "Drink",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  // Text(
                  //   "See all",
                  //   style: GoogleFonts.poppins(
                  //     fontSize: 16,
                  //     fontWeight: FontWeight.w500,
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 18),

              //  FILTERED PRODUCTS LIST
              SizedBox(
                height: 290,
                child: products.when(
                  data: (data) {
                    final productList = data;

                    final filteredProducts = productList.asMap().entries.where((
                      entry,
                    ) {
                      final product = entry.value;

                      // Product name
                      final productName = product["name"]
                          .toString()
                          .toLowerCase();

                      // Search
                      final matchesSearch = productName.contains(searchText);

                      // Product's foreign key
                      final productCateId = product["cate_id"];

                      // Category
                      final matchesCategory =
                          selectedCategoryId == null ||
                          productCateId.toString() ==
                              selectedCategoryId.toString();

                      return matchesSearch && matchesCategory;
                    }).toList();

                    if (filteredProducts.isEmpty) {
                      return const Center(
                        child: Text(
                          "No products found",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final pro = filteredProducts[index].value;

                        final originalIndex = filteredProducts[index].key;

                        final imagePath =
                            imgDrinks[originalIndex % imgDrinks.length];

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetail(
                                  name: pro["name"].toString(),
                                  image: imagePath,
                                  price:
                                      double.tryParse(
                                        pro["price"].toString(),
                                      ) ??
                                      0.0,
                                  description: pro["description"].toString(),
                                  productId:
                                      int.tryParse(pro["id"].toString()) ?? 0,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            width: 190,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(15),
                                bottomRight: Radius.circular(15),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(1),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: SizedBox(
                                      width: 190,
                                      height: 150,
                                      child: Image.asset(
                                        imagePath,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Padding(
                                  padding: const EdgeInsets.only(left: 10),
                                  child: Text(
                                    pro["name"].toString(),
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 10,
                                    right: 5,
                                  ),
                                  child: Text(
                                    pro["description"].toString(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(fontSize: 15),
                                  ),
                                ),

                                const Spacer(),

                                Row(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 10),
                                      child: Text(
                                        "\$${pro["price"]}",
                                        style: const TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17,
                                        ),
                                      ),
                                    ),

                                    const Spacer(),

                                    IconButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => ProductDetail(
                                              name: pro["name"].toString(),
                                              image: imagePath,
                                              price:
                                                  double.tryParse(
                                                    pro["price"].toString(),
                                                  ) ??
                                                  0.0,
                                              description: pro["description"]
                                                  .toString(),
                                              productId:
                                                  int.tryParse(
                                                    pro['id'].toString(),
                                                  ) ??
                                                  0,
                                            ),
                                          ),
                                        );
                                        // final productWithImage = {
                                        //   ...pro,
                                        //   "image": imagePath,
                                        // };

                                        // ref
                                        //     .read(cartProvider.notifier)
                                        //     .addToCart(productWithImage);

                                        // ScaffoldMessenger.of(
                                        //   context,
                                        // ).showSnackBar(
                                        //   SnackBar(
                                        //     content: Text(
                                        //       'Added success.',
                                        //       style: GoogleFonts.poppins(
                                        //         fontSize: 18,
                                        //         color: Colors.white,
                                        //         fontWeight: FontWeight.w500,
                                        //       ),
                                        //     ),
                                        //     duration: const Duration(seconds: 1),
                                        //     backgroundColor: Colors
                                        //         .green, // Message background color
                                        //   ),
                                        // );
                                      },
                                      icon: const Icon(
                                        Icons.add_box,
                                        color: Color(0xFF6B2D34),
                                        size: 30,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text(err.toString()),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: Text(
                        "Enjoy with it",
                        style: GoogleFonts.waterfall(
                          fontSize: 55,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF6B2D34),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: SizedBox(
                        width: 90,
                        height: 127,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: ImageSlideshow(
                            width: 90,
                            height: 120,
                            indicatorColor: const Color(0xFF6B2D34),
                            indicatorBackgroundColor: Colors.grey,
                            autoPlayInterval: 3000,
                            isLoop: true,
                            children: [
                              ...imagesCategories.map((image) {
                                return Image.asset(image, fit: BoxFit.contain);
                              }),
                              ...imgDrinks.map((image) {
                                return Image.asset(image, fit: BoxFit.cover);
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
