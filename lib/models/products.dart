class ProductModel {
  final int id;
  final String name;
  final int cateId;
  final double price;
  final String description;

  ProductModel({
    required this.id,
    required this.name,
    required this.cateId,
    required this.price,
    required this.description,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: int.tryParse(
            json['id']?.toString() ?? '',
          ) ??
          0,

      name: json['name']?.toString() ?? 'Unknown Product',

      cateId: int.tryParse(
            json['cate_id']?.toString() ?? '',
          ) ??
          0,

      price: double.tryParse(
            json['price']?.toString() ?? '',
          ) ??
          0,

      description: json['description']?.toString() ?? '',
    );
  }
}