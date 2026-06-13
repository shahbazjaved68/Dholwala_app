import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

// Full-screen centered loading overlay with wave-from-bottom animation
// Uses SpinKitWave with type: SpinKitWaveType.start (starts from bottom)
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // ignore: deprecated_member_use
      color: Colors.black.withOpacity(0.35), //  subtle dim background
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Wave spinner - starts from bottom (like water rising)
            SpinKitWave(
              color: Color(0xFF4CAF50), // green - change to your brand color
              size: 65.0,               // bigger for better visibility
              type: SpinKitWaveType.start, // IMPORTANT: starts from bottom
            ),
            SizedBox(height: 28),

            // Optional message (can remove if not needed)
            Text(
              "Loading...",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// Helper: shows overlay for fixed time (or until real async finishes)

Future<void> showLoadingOverlay(
  BuildContext context, {
  Duration duration = const Duration(seconds: 4),
}) async {
  showDialog(
    context: context,
    barrierDismissible: false, // user can't tap outside to dismiss
    builder: (BuildContext dialogContext) {
      return const LoadingOverlay();
    },
  );

  // Auto-dismiss after duration
  await Future.delayed(duration);

  // Safe pop if context still valid
  if (context.mounted && Navigator.canPop(context)) {
    Navigator.of(context).pop();
  }
}