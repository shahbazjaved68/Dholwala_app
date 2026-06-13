import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Privacy Policy",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                "Privacy Policy — Dhol Wala",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Dhol Wala respects your privacy and is committed to protecting your personal information.",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade800,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 24),
              _buildSectionTitle("Information We Collect"),
              const SizedBox(height: 8),
              Text(
                "When you sign up, we collect:",
                style: _bodyStyle(),
              ),
              const SizedBox(height: 8),
              _buildBulletItem("Full Name"),
              _buildBulletItem("Email Address"),
              _buildBulletItem("Phone Number"),
              _buildBulletItem("Password"),
              const SizedBox(height: 8),
              Text(
                "Your password is securely encrypted and stored using Firebase Authentication.",
                style: _bodyStyle(),
              ),

              const SizedBox(height: 24),
              _buildSectionTitle("How We Use Your Information"),
              const SizedBox(height: 8),
              _buildBulletItem("To create and manage your account"),
              _buildBulletItem("To allow login and password reset"),
              _buildBulletItem(
                  "To process event bookings (Barat, Mehndi, Birthday, Custom Events)"),
              _buildBulletItem(
                  "To send booking details to the service owner so they can contact you"),

              const SizedBox(height: 24),
              _buildSectionTitle("Data Security"),
              const SizedBox(height: 8),
              Text(
                "We use Firebase security measures to protect your data from unauthorized access.",
                style: _bodyStyle(),
              ),

              const SizedBox(height: 24),
              _buildSectionTitle("Data Stored"),
              const SizedBox(height: 8),
              Text(
                "Your booking details are only stored in Firebase.",
                style: _bodyStyle(),
              ),

              const SizedBox(height: 24),
              _buildSectionTitle("Changes to This Policy"),
              const SizedBox(height: 8),
              Text(
                "We may update this Privacy Policy from time to time.",
                style: _bodyStyle(),
              ),

              const SizedBox(height: 24),
              _buildSectionTitle("Contact Us"),
              const SizedBox(height: 8),
              Text(
                "If you have any questions, contact us at:",
                style: _bodyStyle(),
              ),
              const SizedBox(height: 4),
              Text(
                "abdurraheem0035@gmail.com",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildBulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "• ",
            style: TextStyle(fontSize: 15, color: Colors.black87, height: 1.5),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _bodyStyle() {
    return const TextStyle(
      fontSize: 15,
      color: Colors.black87,
      height: 1.5,
    );
  }
}