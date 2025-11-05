import 'package:flutter/material.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Color _background = Color(0xFF3EA247); // green similar to provided art

  @override
  void initState() {
    super.initState();
    // after 5 seconds navigate to HomeScreen
    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          // Center the title block both vertically and horizontally
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Text(
                'SOUTH EAST ASIA',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.amber[600],
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'AGRICULTURE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 46,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.8,
                ),
              ),

              const SizedBox(height: 18),

              // Subtitle box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Colors.white,
                child: const Text(
                  'Livestock Fishery Agriculture:  News & Buyers Guide',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
