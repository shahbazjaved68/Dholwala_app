import 'package:dholapp/services/firebase_auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';

import '../components/custom_text_field.dart';

// ────────────────────────────────────────────────────────────────
// Signup form with improved phone field (no clipping on country selector)
// ────────────────────────────────────────────────────────────────
class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final FirebaseAuthService _authService = FirebaseAuthService();

  bool _isLoading = false;
  PhoneNumber? _selectedPhone;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final phone = _selectedPhone?.phoneNumber ?? _phoneController.text.trim();

    final success = await _authService.signUpWithEmailAndPassword(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: phone,
      password: _passwordController.text,
      context: context,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created! Verification link sent.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 4),
        ),
      );

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          DefaultTabController.of(context).animateTo(0);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),

            CustomTextField(
              label: "Full Name",
              controller: _fullNameController,
              prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Full name is required';
                if (v.trim().length < 2) return 'Name too short';
                return null;
              },
            ),

            CustomTextField(
              label: "Email Address",
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.email_outlined, color: Colors.grey),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email is required';
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
                  return 'Invalid email';
                }
                return null;
              },
            ),

            // ─── Phone field ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: InternationalPhoneNumberInput(
                onInputChanged: (number) => _selectedPhone = number,
                selectorConfig: const SelectorConfig(
                  selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                  setSelectorButtonAsPrefixIcon: true,
                  leadingPadding: 16,               // ← increased → more space left side
                  trailingSpace: false,
                  // ← important - prevents tight join
                ),
                 spaceBetweenSelectorAndTextField: 12,
                ignoreBlank: false,
                autoValidateMode: AutovalidateMode.disabled,
                selectorTextStyle: const TextStyle(color: Colors.black),
                initialValue: PhoneNumber(isoCode: 'PK'),
                textFieldController: _phoneController,
                formatInput: true,
                keyboardType: const TextInputType.numberWithOptions(),
                inputDecoration: InputDecoration(
                  labelText: "Phone Number",
                  prefixIcon: const Icon(Icons.phone_android_outlined, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(color: Colors.blue, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 16,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Phone is required';
                  if (_selectedPhone == null || (_selectedPhone?.phoneNumber?.length ?? 0) < 10) {
                    return 'Invalid phone number';
                  }
                  return null;
                },
              ),
            ),

            CustomTextField(
              label: "Password",
              controller: _passwordController,
              isSecure: true,
              isPasswordField: true,
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required';
                if (v.length < 6) return 'At least 6 characters';
                return null;
              },
            ),

            CustomTextField(
              label: "Confirm Password",
              controller: _confirmPasswordController,
              isSecure: true,
              isPasswordField: true,
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Confirm password is required';
                if (v != _passwordController.text) return 'Passwords do not match';
                return null;
              },
            ),

            const SizedBox(height: 36),

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSignup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: _isLoading
                    ? const SpinKitWave(color: Colors.white, size: 30.0)
                    : const Text(
                        "Sign Up",
                        style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600),
                      ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}