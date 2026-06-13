import 'dart:convert';
import 'package:dholapp/models/dholapp_model.dart';
import 'package:dholapp/screens/event_details_screen.dart';
import 'package:dholapp/screens/privacy_policy_screen.dart';
import 'package:dholapp/services/firebase_auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseAuthService _authService = FirebaseAuthService();

  String _userName = "Loading...";
  bool _isUserLoading = true;

  // Data lists — all four categories shown on home
  List<DholappModel> _baratEvents    = [];
  List<DholappModel> _mehndiEvents   = [];
  List<DholappModel> _birthdayEvents = [];
  List<DholappModel> _customEvents   = [];

  bool _dataLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadAllEvents();
  }

  // ────────────────────────────────────────────────────────────────
  // Load logged-in user's name from Firestore / Auth
  // ────────────────────────────────────────────────────────────────
  Future<void> _loadUserName() async {
    try {
      final name = await _authService.getUserFullName();
      if (mounted) {
        setState(() {
          _userName = name.isEmpty ? "Guest" : name;
          _isUserLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isUserLoading = false);
    }
  }

  Future<void> _loadAllEvents() async {
    setState(() {
      _dataLoading = true;
      _errorMessage = null;
    });

    try {
      // ✅ Use rootBundle to load local asset
      final String jsonString = await rootBundle.loadString('assets/data/functions.json');
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final dholapp = json['dholapp'] as Map<String, dynamic>? ?? {};

      // Parse Barat
      final baratRaw = dholapp['Barat'] as List<dynamic>? ?? [];
      _baratEvents = baratRaw
          .map((e) => DholappModel.fromJson(e as Map<String, dynamic>))
          .where((e) => e.isValid)
          .toList();

      // Parse Mehndi
      final mehndiRaw = dholapp['Mehndi'] as List<dynamic>? ?? [];
      _mehndiEvents = mehndiRaw
          .map((e) => DholappModel.fromJson(e as Map<String, dynamic>))
          .where((e) => e.isValid)
          .toList();

      // Parse Birthday
      final birthdayRaw = dholapp['Birthday'] as List<dynamic>? ?? [];
      _birthdayEvents = birthdayRaw
          .map((e) => DholappModel.fromJson(e as Map<String, dynamic>))
          .where((e) => e.isValid)
          .toList();

      // Parse Custom
      final customRaw = dholapp['Custom'] as List<dynamic>? ?? [];
      _customEvents = customRaw
          .map((e) => DholappModel.fromJson(e as Map<String, dynamic>))
          .where((e) => e.isValid)
          .toList();
    } catch (e) {
      _errorMessage = "Failed to load events: $e";
      debugPrint(_errorMessage);
    }

    if (mounted) {
      setState(() => _dataLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,

      appBar: AppBar(
        title: _isUserLoading
            ? const Text("Hello, ...")
            : Text(
                "Hello, ${_userName.split(' ').first}",
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 22),
              ),
        centerTitle: false,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        actions: [
          // Privacy Policy button
          IconButton(
            icon: const Icon(Icons.privacy_tip_outlined),
            tooltip: "Privacy Policy",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacyPolicyScreen(),
                ),
              );
            },
          ),
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              await _authService.signOut();
              if (mounted) {
                // ignore: use_build_context_synchronously
                Navigator.pushReplacementNamed(context, '/');
              }
            },
          ),
        ],
      ),

      body: SafeArea(
        child: _dataLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.red))
            : _buildContent(),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Main content: welcome + 4 sections using Column and ListView
  // ────────────────────────────────────────────────────────────────
  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome message
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome to Dhol wala App!",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Celebrate your special day with traditional beats & joy",
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Barat section
          _buildCategorySection(
            title: "Barat Events",
            events: _baratEvents,
            color: Colors.red.shade700,
          ),

          const SizedBox(height: 32),

          // Mehndi section
          _buildCategorySection(
            title: "Mehndi Events",
            events: _mehndiEvents,
            color: Colors.orange.shade800,
          ),

          const SizedBox(height: 32),

          // Birthday section
          _buildCategorySection(
            title: "Birthday Events",
            events: _birthdayEvents,
            color: Colors.purple.shade700,
          ),

          const SizedBox(height: 32),

          // Custom section
          _buildCategorySection(
            title: "Custom Events",
            events: _customEvents,
            color: Colors.teal.shade700,
          ),

          const SizedBox(height: 48),

          // Error display
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          const SizedBox(height: 60),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Reusable section: title + list of cards displayed in column
  // ────────────────────────────────────────────────────────────────
  Widget _buildCategorySection({
    required String title,
    required List<DholappModel> events,
    required Color color,
  }) {
    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Text(
          "No $title available",
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),

        // Column of cards (ListView effect but in Column)
        ...events.map((event) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildEventCard(event, color),
        )),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Single event card used on home screen - Full width card
  // Taps open shared EventDetailScreen
  // ────────────────────────────────────────────────────────────────
  Widget _buildEventCard(DholappModel event, Color titleColor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EventDetailScreen(event: event),
          ),
        );
      },
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: titleColor,
              child: Text(
                event.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Image - Full width with fixed height
            Container(
              width: double.infinity,
              height: 200,
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  event.imageUrl.isNotEmpty
                      ? event.imageUrl
                      : 'assets/functionpics/dholwala_banner.jpeg',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  // ignore: unnecessary_underscores
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Icon(Icons.broken_image, size: 60, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),

            // Description
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text(
                event.description,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade800,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}