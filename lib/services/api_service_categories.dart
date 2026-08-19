import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Categories extends AsyncNotifier<List<Map<String, dynamic>>> {
  @override
  FutureOr<List<Map<String, dynamic>>> build() => fetchCategories();

  final _dio = Dio();
  final baseUrl = "http://10.0.2.2:3000";
  Future<List<Map<String, dynamic>>> fetchCategories() async {
    final res = await _dio.get("$baseUrl/categories");
    return List<Map<String, dynamic>>.from(res.data);
  }

  Future<void> createCategories(Map<String, dynamic> data) async {
    await _dio.post("$baseUrl/categories", data: data);
    ref.invalidateSelf();
  }

  Future<void> updateCategories(int id, Map<String, dynamic> data) async {
    await _dio.put("$baseUrl/categories/$id", data: data);
    ref.invalidateSelf();
  }
  // Future<Map<String, dynamic>> deleteCategories(int id) async {
  //   try {
  //     final res = await _dio.delete("$baseUrl/categories/$id");

  //     ref.invalidateSelf();
  //     return Map<String, dynamic>.from(res.data);
  //   } catch (e) {
  //     return {"message": e.toString()};
  //   }
  // }
  Future<Map<String, dynamic>> deleteCategories(int id) async {
    try {
      final res = await _dio.delete("$baseUrl/categories/$id");

      ref.invalidateSelf();

      return {
        "success": true,
        "message": res.data["message"] ?? "Category deleted successfully",
      };
    } on DioException catch (e) {
      return {
        "success": false,
        "message": e.response?.data?["message"] ?? "Failed to delete category",
      };
    }
  }
}

final categoryProvider = AsyncNotifierProvider(Categories.new);
