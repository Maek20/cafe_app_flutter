import 'dart:convert';

import 'package:cafe_app/models/products.dart';
import 'package:http/http.dart' as http;


class ProductService {
  // Change this to your Laravel API URL
  final String baseUrl = 'http://10.0.2.2:8000/api';

  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: {
          'Accept': 'application/json',
        },
      );

      print('Products status: ${response.statusCode}');
      print('Products response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);


        if (data is List) {
          return data
              .map(
                (json) => ProductModel.fromJson(
                  json as Map<String, dynamic>,
                ),
              )
              .toList();
        }

        throw Exception(
          'Invalid products response format',
        );
      }

      throw Exception(
        'Failed to load products: ${response.statusCode}',
      );
    } catch (e) {
      print('Get products error: $e');
      rethrow;
    }
  }
}