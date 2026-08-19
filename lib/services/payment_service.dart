import 'dart:convert';

import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PaymentService {
  final String baseUrl = 'http://10.0.2.2:8000/api';

  // =====================================================
  // CHECKOUT
  // =====================================================

  Future<int> checkout({
    required String address,
    required String phone,
    required List<Map<String, dynamic>> items,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      throw Exception('Please login first.');
    }

    int? orderId;

    try {
      print('==============================');
      print('CHECKOUT');
      print('Items: $items');

      // =================================================
      // 1. CREATE ORDER + PAYMENT INTENT
      // =================================================

      final response = await http.post(
        Uri.parse('$baseUrl/create-payment-intent'),
        headers: {
          'Content-Type': 'application/json',

          'Accept': 'application/json',

          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'address': address, 'phone': phone, 'items': items}),
      );

      print(
        'Create PaymentIntent status: '
        '${response.statusCode}',
      );

      print('Response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Create payment failed: '
          '${response.body}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Payment failed');
      }

      final clientSecret = data['clientSecret'].toString();

      orderId = int.parse(data['order_id'].toString());

      print('Order ID: $orderId');

      print('Amount: ${data['amount']}');

      // =================================================
      // 2. INITIALIZE STRIPE
      // =================================================

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,

          merchantDisplayName: 'Coffee Shop',
        ),
      );

      // =================================================
      // 3. SHOW STRIPE PAYMENT SHEET
      // =================================================

      await Stripe.instance.presentPaymentSheet();

      print('Stripe PaymentSheet completed');

      // =================================================
      // 4. CONFIRM PAYMENT WITH LARAVEL
      // =================================================

      await confirmPayment(token: token, orderId: orderId);

      print('Payment confirmed');

      // =================================================
      // 5. SUCCESS
      // =================================================

      return orderId;
    }
    // ===================================================
    // STRIPE ERROR
    // ===================================================
    on StripeException catch (e) {
      print('==============================');

      print('STRIPE ERROR');

      print('Code: ${e.error.code}');

      print(
        'Message: '
        '${e.error.localizedMessage}',
      );

      // =================================================
      // USER CANCELLED PAYMENT
      // =================================================

      if (e.error.code == FailureCode.Canceled) {
        print('User cancelled payment');

        // Delete pending order
        if (orderId != null) {
          await cancelOrder(token: token, orderId: orderId);
        }

        throw Exception('PAYMENT_CANCELLED');
      }

      // =================================================
      // OTHER STRIPE ERROR
      // =================================================

      if (orderId != null) {
        await cancelOrder(token: token, orderId: orderId);
      }

      throw Exception(e.error.localizedMessage ?? 'Stripe payment failed');
    }
    // ===================================================
    // OTHER ERROR
    // ===================================================
    catch (e) {
      print('==============================');

      print('PAYMENT ERROR');

      print(e);

      // If order was created but
      // something failed afterward,
      // delete pending order.
      if (orderId != null) {
        await cancelOrder(token: token, orderId: orderId);
      }

      rethrow;
    }
  }

  // =====================================================
  // CONFIRM PAYMENT
  // =====================================================

  Future<void> confirmPayment({
    required String token,
    required int orderId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/confirm-payment'),
      headers: {
        'Content-Type': 'application/json',

        'Accept': 'application/json',

        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'order_id': orderId}),
    );

    print(
      'Confirm payment status: '
      '${response.statusCode}',
    );

    print(
      'Confirm payment response: '
      '${response.body}',
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Confirm payment failed: '
        '${response.body}',
      );
    }

    final data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Payment confirmation failed');
    }
  }

  // =====================================================
  // CANCEL / DELETE PENDING ORDER
  // =====================================================

  Future<void> cancelOrder({
    required String token,
    required int orderId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/cancel-order'),
        headers: {
          'Content-Type': 'application/json',

          'Accept': 'application/json',

          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'order_id': orderId}),
      );

      print(
        'Cancel order status: '
        '${response.statusCode}',
      );

      print(
        'Cancel order response: '
        '${response.body}',
      );

      if (response.statusCode != 200) {
        print('Failed to cancel order');
      }
    } catch (e) {
      print('Cancel order error: $e');
    }
  }
}
