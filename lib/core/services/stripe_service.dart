import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:project/config/app_config.dart';

import 'package:http/http.dart' as http;
import 'package:project/features/auth/presentation/settings_page.dart';

class StripeService {
  StripeService._();
  static final StripeService instance = StripeService._();
  final apiUrl = AppConfig.apiUrl;

  Future<void> handleFullPaymentFlow({
    required String token,
    required BillingDetails billingDetails,
    required BuildContext context,
  }) async {
    try {
      final clientSecret = await createPaymentIntent(token);
      //final clientSecret="pi_3RGPJDCcDUbvCfQ812oAwyY6_secret_pa60SlkcIgBBP9uDtgBNHfOM0";
      if (clientSecret == null) return;

      //print('client secret : $clientSecret');

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'crossPlatform',
          billingDetails: billingDetails,
          style: ThemeMode.light,
        ),
      );

      await Stripe.instance.presentPaymentSheet();
      bool success = await confirmBackendPremium(token);
      if (success) {
        SnackBar(content: Text('confirmed payment'));
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => SettingsPage()),
        );
      }
    } catch (e) {
      if (e is StripeException) {
        print('Stripe error: ${e.error.localizedMessage}');
      } else {
        print('Unexpected error: $e');
      }
    }
  }

  Future<String?> createPaymentIntent(String token) async {
    // Map<String,dynamic> data = {
    //   "amount":5000,
    //   "currency":'EGP',
    // };
    final response = await http.post(
      Uri.parse('$apiUrl/api/payments/create-payment-intent'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({}),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['clientSecret'];
    } else {
      print('Failed to create payment intent: ${response.body}');
      SnackBar(
        content: Text('Failed to create payment intent: ${response.body}'),
      );
      return null;
    }
  }

  Future<bool> confirmBackendPremium(String token) async {
    final response = await http.post(
      Uri.parse('$apiUrl/api/payments/confirm'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Confirm failed: ${response.body}');
      return false;
    }
  }
}
