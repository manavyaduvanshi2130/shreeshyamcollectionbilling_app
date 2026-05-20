import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _mobileNumberController = TextEditingController();

  @override
  void dispose() {
    _shopNameController.dispose();
    _ownerNameController.dispose();
    _mobileNumberController.dispose();
    super.dispose();
  }

  void _login() {
    if (_formKey.currentState!.validate()) {
      // Save the input values to app constants
      shopName = _shopNameController.text.trim();
      ownerName = _ownerNameController.text.trim();
      ownerMobile = _mobileNumberController.text.trim();

      // Navigate to home screen
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withAlpha((0.8 * 255).round()),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 60),
                  // App Logo/Title
                  Icon(Icons.storefront, size: 80, color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    _shopNameController.text.isEmpty
                        ? 'Shop Name'
                        : _shopNameController.text,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _ownerNameController.text.isEmpty
                        ? 'Owner Name'
                        : _ownerNameController.text,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white.withAlpha((0.9 * 255).round()),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 60),

                  // Login Form Card
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Login',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),

                          // Shop Name Field
                          CustomTextField(
                            controller: _shopNameController,
                            labelText: 'Shop Name',
                            hintText: 'Enter shop name',
                            prefixIcon: const Icon(Icons.store),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter shop name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Owner Name Field
                          CustomTextField(
                            controller: _ownerNameController,
                            labelText: 'Owner Name',
                            hintText: 'Enter owner name',
                            prefixIcon: const Icon(Icons.person),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter owner name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Mobile Number Field
                          CustomTextField(
                            controller: _mobileNumberController,
                            labelText: 'Mobile Number',
                            hintText: 'Enter mobile number',
                            keyboardType: TextInputType.phone,
                            prefixIcon: const Icon(Icons.phone),
                            maxLength: 10,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter mobile number';
                              }
                              if (value.trim().length != 10) {
                                return 'Please enter valid 10-digit mobile number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Login Button
                          CustomButton(
                            text: 'Login',
                            onPressed: _login,
                            fullWidth: true,
                            height: 50,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Powered by Text
                  Text(
                    'Powered by 2130 GROUP',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withAlpha((0.8 * 255).round()),
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
