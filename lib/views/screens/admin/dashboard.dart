import 'package:cafe_app/views/screens/admin/categories/list_categories.dart';
import 'package:cafe_app/views/screens/admin/orders/acc.dart';
import 'package:cafe_app/views/screens/admin/drinks/list_product.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int select = 0;
  List<Widget> screen = [
    const ManageProduct(),
    const ListCategories(),
    const AccountScreen(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screen[select],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Color(0xFFF8E8CC),
        currentIndex: select,
        onTap: (value) {
          setState(() {
            select = value;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Iconsax.coffee_copy),
            label: "Drink",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.category_2_copy),
            label: "Category",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Account"),
        ],
      ),
    );
  }
}
