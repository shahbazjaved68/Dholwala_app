import 'package:flutter/material.dart';

// Reusable styled TabBar component
// All styling centralized here → easy to change globally
class CustomTabBar extends StatelessWidget {
  final TabController? controller;
  final List<Widget> tabs;

  const CustomTabBar({
    super.key,
    this.controller,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      labelColor: Colors.blue,
      unselectedLabelColor: Colors.grey.shade600,
      labelStyle: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      indicatorColor: Colors.blue,
      indicatorWeight: 4.0,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorPadding: const EdgeInsets.symmetric(horizontal: 16),
      tabs: tabs,
    );
  }
}