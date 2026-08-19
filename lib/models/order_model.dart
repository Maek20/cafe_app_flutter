class OrderModel {
  final int id;
  final double amount;
  final String status;
  final String createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderModel(
      id: int.tryParse(
            json['id']?.toString() ?? '',
          ) ??
          0,

      amount: double.tryParse(
            json['amount']?.toString() ?? '',
          ) ??
          0,

      status:
          json['status']?.toString() ?? 'unknown',

      createdAt:
          json['created_at']?.toString() ?? '',

      items: (json['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(
            (item) => OrderItemModel.fromJson(item),
          )
          .toList(),
    );
  }
}

class OrderItemModel {
  final int productId;
  final int quantity;
  final double amount;

  OrderItemModel({
    required this.productId,
    required this.quantity,
    required this.amount,
  });

  factory OrderItemModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderItemModel(
      productId: int.tryParse(
            json['product_id']?.toString() ?? '',
          ) ??
          0,

      quantity: int.tryParse(
            json['quantity']?.toString() ?? '',
          ) ??
          0,

      amount: double.tryParse(
            json['amount']?.toString() ?? '',
          ) ??
          0,
    );
  }
}