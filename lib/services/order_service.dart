import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_model.dart';

class OrderService {
  final String baseUrl = 'http://10.0.2.2:8000/api';

  Future<List<OrderModel>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      throw Exception('Please login first.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    print('Orders status: ${response.statusCode}');
    print('Orders response: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to load orders: ${response.body}');
    }

    final data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Failed to load orders');
    }

    return (data['orders'] as List)
        .map((order) => OrderModel.fromJson(order))
        .toList();
  }

  Future<void> deleteOrder(int orderId) async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      throw Exception('Please login first.');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/orders/$orderId'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    print('Delete order status: ${response.statusCode}');
    print('Delete order response: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to delete order: ${response.body}');
    }
  }
}
