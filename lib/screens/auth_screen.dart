import 'package:flutter/material.dart';

import '../components/custom_tab_bar.dart';
import '../widgets/login_form.dart';
import '../widgets/signup_form.dart';

// ────────────────────────────────────────────────────────────────
// Main authentication screen with Login & Signup tabs
// ────────────────────────────────────────────────────────────────
class AuthScreen extends StatefulWidget {
  final int initialTab;

  const AuthScreen({
    super.key,
    this.initialTab = 0, // 0 = Login, 1 = Signup
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              children: [
                const SizedBox(height: 32),

                // ─── Wider logo - fills available width (same as tabbar/forms) ───────
                Container(
                  width: double.infinity, // ← takes full width inside padding
                  constraints: const BoxConstraints(
                    maxHeight: 180, // prevent it from becoming too tall on large screens
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: Colors.black.withOpacity(0.14),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: AspectRatio(
                      aspectRatio: 1.3, // ← wider than square (adjust 1.1–1.6 as you like)
                      child: Image.asset(
                        'assets/functionpics/welcome_dhol_image.jpeg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 36),

                CustomTabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: "Login"),
                    Tab(text: "Signup"),
                  ],
                ),

                const SizedBox(height: 28),

                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.54,
                  child: TabBarView(
                    controller: _tabController,
                    children: const [
                      LoginForm(),
                      SignupForm(),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}