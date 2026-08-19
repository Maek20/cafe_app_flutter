import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Products extends AsyncNotifier<List<Map<String, dynamic>>> {
  @override
  FutureOr<List<Map<String, dynamic>>> build() => fetchProducts();

  final dio = Dio();
  final baseUrl = "http://10.0.2.2:3000";
  Future<List<Map<String, dynamic>>> fetchProducts() async {
    final res = await dio.get("$baseUrl/products");
    return List<Map<String, dynamic>>.from(res.data);
  }

  Future<void> createProducts(Map<String,dynamic> data) async{
    await dio.post("$baseUrl/products",data: data);
    ref.invalidateSelf();
  }

  Future<void> updateProduct(int id, Map<String, dynamic> data) async {
    await dio.put("$baseUrl/products/$id", data: data);
    ref.invalidateSelf();
  }
  Future<Map<String, dynamic>> deleteProducts(int id) async {
    try {
      final res = await dio.delete("$baseUrl/products/$id");

      ref.invalidateSelf();
      return Map<String, dynamic>.from(res.data);
    } catch (e) {
      return {"message": e.toString()};
    }
  }
}

final fetchProductsData = AsyncNotifierProvider(Products.new);
