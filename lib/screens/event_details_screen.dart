// lib/screens/event_detail_screen.dart
// Reusable detail screen for ALL event types (Barat, Mehndi, Birthday, Custom)
// Receives DholappModel and shows full information
// Updated with "Book Dholwala Now" button

import 'package:flutter/material.dart';
import '../models/dholapp_model.dart';
import '../components/custom_button.dart';
import 'booking_form_screen.dart';

class EventDetailScreen extends StatelessWidget {
  final DholappModel event;

  const EventDetailScreen({
    super.key,
    required this.event,
  });

  @override
  Widget build(BuildContext context) {
    // Optional: choose color based on title (you can improve this later)
    Color appBarColor = Colors.red.shade700;
    if (event.title.toLowerCase().contains('mehndi')) {
      appBarColor = Colors.orange.shade800;
    } else if (event.title.toLowerCase().contains('birthday')) {
      appBarColor = Colors.purple.shade700;
    } else if (event.title.toLowerCase().contains('custom')) {
      appBarColor = Colors.teal.shade700;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
        backgroundColor: appBarColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero / large image
                  Hero(
                    tag: 'event-image-${event.id}', // optional: nice transition
                    child: Image.asset(
                      event.imageUrl.isNotEmpty 
                          ? event.imageUrl 
                          : 'assets/functionpics/dholwala_banner.jpeg',
                      width: double.infinity,
                      height: 300,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 300,
                          color: Colors.grey.shade300,
                          child: const Center(
                            child: Icon(Icons.broken_image, size: 100, color: Colors.grey),
                          ),
                        );
                      },
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          event.title,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                        ),

                        const SizedBox(height: 12),

                        // Short description
                        Text(
                          event.description,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey.shade800,
                                height: 1.4,
                              ),
                        ),

                        const SizedBox(height: 28),

                        // Long details / package info
                        Text(
                          "Package Details",
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: appBarColor,
                              ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          event.details,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                height: 1.6,
                                color: Colors.grey.shade700,
                              ),
                        ),

                        const SizedBox(height: 100), // Extra space for the button
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Fixed Bottom Button - Book Dholwala Now
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  // ignore: deprecated_member_use
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: CustomButton(
                text: 'Book Dholwala Now',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingFormScreen(event: event),
                    ),
                  );
                },
                icon: Icons.calendar_today,
                backgroundColor: appBarColor,
                height: 56,
              ),
            ),
          ),
        ],
      ),
    );
  }
}