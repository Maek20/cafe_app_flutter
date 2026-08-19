import 'package:cafe_app/views/screens/customers/profile/accountscreen.dart';
import 'package:cafe_app/views/screens/customers/cart/cartscreen.dart';
import 'package:cafe_app/views/screens/customers/menu.dart';
import 'package:cafe_app/views/screens/customers/orders/orderscreen.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class IndexScreen extends StatefulWidget {
  const IndexScreen({super.key});

  @override
  State<IndexScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<IndexScreen> {
  int select = 0;

  List<Widget> screen = [
    const MenuScreen(),
    const CartScreen(),
    const MyOrdersScreen(),
    const AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: Center(child: Text("Coffee Menu"))),
      body: screen[select],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Color(0xFFF8E8CC),
        fixedColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        currentIndex: select,
        onTap: (value) {
          setState(() {
            select = value;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Iconsax.menu_board_copy),
            label: "Menu",
          ),
          BottomNavigationBarItem(icon: Icon(Iconsax.card_copy), label: "Card"),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.receipt_copy),
            label: "Ordered",
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.user_copy),
            label: "Account",
          ),
        ],
      ),
    );
  }
}
