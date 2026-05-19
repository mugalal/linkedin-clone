import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:project/core/services/stripe_service.dart';
import '../../../../core/services/auth_service.dart';

class PremiumPage extends ConsumerStatefulWidget {
  const PremiumPage({super.key});

  @override
  ConsumerState<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends ConsumerState<PremiumPage> {
  final _formKey = GlobalKey<FormState>();
  String? selectedCountry;
  CardFieldInputDetails? _card;

  final _countries = [
    'Egypt',
    'Saudi Arabia',
    'United Arab Emirates',
    'Morocco',
    'Algeria',
    'Tunisia',
    'Jordan',
    'Lebanon',
    'Iraq',
    'Syria',
    'Palestine',
    'Sudan',
    'Libya',
    'Yemen',
    'Qatar',
    'Bahrain',
    'Kuwait',
    'Oman',
    'Mauritania',
    'Somalia',
    'Djibouti',
    'Comoros',
    'United States',
    'Canada',
    'Germany',
    'France',
    'United Kingdom',
    'Italy',
    'Spain',
    'Turkey',
    'Pakistan',
    'India',
    'Indonesia',
    'Malaysia',
    'Nigeria',
    'South Africa',
    'Brazil',
    'Mexico',
    'Russia',
    'China',
    'Japan',
    'South Korea',
    'Thailand',
    'Vietnam',
    'Australia',
    'Netherlands',
    'Sweden',
    'Switzerland',
    'Norway',
    'New Zealand',
    'Philippines',
  ];

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      filled: true,
      fillColor: Colors.grey[100],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 10),
              Row(
                children: [
                  InkWell(
                    child: Icon(Icons.arrow_back, size: 28),
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                value: 0.99,
                backgroundColor: Colors.grey[300],
                color: Colors.green[700],
                minHeight: 6,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "PREMIUM",
                    style: TextStyle(
                      letterSpacing: 1,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const Text(
                "Join the millions of members using Premium to get ahead.",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                "Billing Information",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                initialValue: '50\$',
                decoration: _inputDecoration("Subscription Price"),
                readOnly: true,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                decoration: _inputDecoration("Country"),
                value: selectedCountry,
                items:
                    _countries
                        .map(
                          (country) => DropdownMenuItem(
                            value: country,
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/images/${country.toLowerCase().replaceAll(' ', '_')}.png',
                                  width: 24,
                                  height: 24,
                                  errorBuilder:
                                      (context, _, __) =>
                                          const SizedBox(width: 24),
                                ),
                                const SizedBox(width: 10),
                                Text(country),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (val) => setState(() => selectedCountry = val),
                validator: (value) => value == null ? "Select a country" : null,
              ),
              const SizedBox(height: 30),
              const Text("Card Details", style: TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              CardField(
                onCardChanged: (card) {
                  setState(() {
                    _card = card;
                  });
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() &&
                      _card?.complete == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Processing Payment...')),
                    );

                    final token = await UserSessionService().token;
                    final email = await UserSessionService().email;

                    await StripeService.instance.handleFullPaymentFlow(
                      token: token ?? '',
                      billingDetails: BillingDetails(email: email),
                      context: context,
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please complete all fields and card details',
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A66C2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Upgrade Now",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
