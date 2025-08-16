import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/user_controller.dart';
import 'main_scaffold.dart';

class NameEntryPage extends StatefulWidget {
  const NameEntryPage({super.key});

  @override
  State<NameEntryPage> createState() => _NameEntryPageState();
}

class _NameEntryPageState extends State<NameEntryPage> {
  final _nameController = TextEditingController();

  void _saveName() async {
    final name = _nameController.text;

    if (name.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('name has to be entered')),
        );
      }
      return; // Stop processing if the name is empty or only whitespace
    }

    // If the name is not empty after trimming, proceed to set it with UserController
    await context.read<UserController>().setName(name);
    
    // Navigate if the name was set successfully (no error from UserController)
    // and the name is not null (which implies it was accepted by UserController)
    if (mounted && context.read<UserController>().nameError == null && context.read<UserController>().name != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScaffold()),
      );
    }
    // The TextField will still display errors from UserController (e.g., for length)
    // via its errorText property, if context.read<UserController>().nameError is not null.
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch UserController to rebuild when nameError changes
    final userController = context.watch<UserController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Enter Your Name')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Your Name',
                border: const OutlineInputBorder(),
                errorText: userController.nameError, // Display error from UserController
                errorStyle: const TextStyle(color: Colors.red), // Style for the error
              ),
              onSubmitted: (_) => _saveName(),
              maxLength: 30, // Optional: visually guide user, controller does real check for 25
            ),
            const SizedBox(height: 4), // Reduced space if errorText is present
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saveName,
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
