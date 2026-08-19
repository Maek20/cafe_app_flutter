import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartItem {
  final Map<String, dynamic> products;
  int qty;

  CartItem({required this.products, this.qty = 1});

  double get total {
    final price = double.tryParse(products["price"].toString()) ?? 0;

    return price * qty;
  }
}

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    return [];
  }

  // void addToCart(Map<String, dynamic> product) {
  //   final index = state.indexWhere(
  //         (item) => item.products['id'] == product['id'],
  //   );

  //   if (index != -1) {
  //     final item = state[index];

  //     state = [
  //       ...state.sublist(0, index),
  //       CartItem(
  //         products: item.products,
  //         qty: item.qty + 1,
  //       ),
  //       ...state.sublist(index + 1),
  //     ];
  //   } else {
  //     state = [
  //       ...state,
  //       CartItem(
  //         products: product,
  //         qty: 1,
  //       ),
  //     ];
  //   }
  // }
  void addToCart(Map<String, dynamic> product) {
    final index = state.indexWhere(
      (item) =>
          item.products['id'] == product['id'] &&
          item.products['size'] == product['size'],
    );

    if (index != -1) {
      final item = state[index];

      state = [
        for (int i = 0; i < state.length; i++)
          if (i == index)
            CartItem(products: item.products, qty: item.qty + 1)
          else
            state[i],
      ];
    } else {
      state = [...state, CartItem(products: product, qty: 1)];
    }
  }

  void increaseQuantity(int productId, String size) {
    final index = state.indexWhere(
      (item) =>
          item.products['id'] == productId && item.products['size'] == size,
    );

    if (index == -1) return;

    final item = state[index];

    state = [
      ...state.sublist(0, index),
      CartItem(products: item.products, qty: item.qty + 1),
      ...state.sublist(index + 1),
    ];
  }

  void decreaseQuantity(int productId, String size) {
    final index = state.indexWhere(
      (item) =>
          item.products['id'] == productId && item.products['size'] == size,
    );

    if (index == -1) return;

    final item = state[index];

    if (item.qty > 1) {
      state = [
        ...state.sublist(0, index),
        CartItem(products: item.products, qty: item.qty - 1),
        ...state.sublist(index + 1),
      ];
    } else {
      removeFromCart(productId, size);
    }
  }

  void removeFromCart(int productId, String size) {
    state = state
        .where(
          (item) =>
              item.products['id'] != productId && item.products['size'] == size,
        )
        .toList();
  }

  void clearCart() {
    state = [];
  }

  double get totalPrice {
    return state.fold(0.0, (sum, item) => sum + item.total);
  }

  // Checkout data
  List<Map<String, dynamic>> get checkoutItems {
    return state.map((item) {
      return {
        'product_id': item.products['id'],
        'quantity': item.qty,
        'size': item.products['size'],
      };
    }).toList();
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);
