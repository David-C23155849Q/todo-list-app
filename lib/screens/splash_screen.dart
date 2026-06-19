import 'package:flutter/material.dart';
import 'todo_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    // 1. Corrected duration to 2 seconds (not 1500!)
    _controller = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 2),
    );
    
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    // 2. Start the fade-in animation
    _controller.forward();

    // 3. Wait for 3 seconds total before pushing the TodoPage
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const TodoPage()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Image.asset('assets/logo.png', width: 120, height: 120),

              const SizedBox(height: 24),

              // App Name
              Text(
                "BunnyTask",
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 8),

              // Tagline/Quote
              Text(
                "Hop to your goals, one task at a time.",
                style: TextStyle(
                    fontSize: 14,
                    color: colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                ),
              ),

              const SizedBox(height: 48),

              // Minimal Loading Indicator
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}