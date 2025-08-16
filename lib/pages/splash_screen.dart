import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/user_controller.dart';
import 'name_entry_page.dart';
import 'main_scaffold.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeAndNavigate();
  }

  Future<void> _initializeAndNavigate() async {
    // It's good practice to ensure the context is still mounted
    // if you have async gaps, especially before navigation.
    if (!mounted) return;

    final userCtrl = context.read<UserController>();

    // Wait for UserController to initialize (load name from storage)
    await userCtrl.initializationDone;

    // Optional: Keep a minimum splash screen time
    // This delay should ideally be after critical async operations like userCtrl.initializationDone
    await Future.delayed(const Duration(seconds: 2)); // Increased delay for visual appeal

    if (!mounted) return; // Check again if the widget is still in the tree

    // After initialization, check the name from UserController
    if (userCtrl.name == null || userCtrl.name!.isEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NameEntryPage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScaffold()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('₹', style: TextStyle(fontSize: 120, color: Colors.white, fontWeight: FontWeight.bold)), // Changed to Rupee symbol
              const SizedBox(height: 24),
              Text(
                'Financial Transactions',
                style: TextStyle(
                  fontSize: 28, // Increased font size
                  fontWeight: FontWeight.bold,
                  color: Colors.white, // Changed text color
                ),
              ),
              const SizedBox(height: 48), // Added more space
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
