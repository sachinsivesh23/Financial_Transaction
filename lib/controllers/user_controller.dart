import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

class UserController extends ChangeNotifier {
  String? _name;
  Future<void>? _initFuture;
  String? _nameError;
  bool _hasWelcomeMessageBeenDismissed = false; // New flag

  UserController() {
    _initFuture = _initialize();
  }

  String? get name => _name;
  String? get nameError => _nameError; // Getter for the error message
  bool get hasWelcomeMessageBeenDismissed => _hasWelcomeMessageBeenDismissed; // Getter for the flag

  Future<void> get initializationDone => _initFuture ??= _initialize();


  Future<void> _initialize() async {
    _name = await StorageService.getUserName();
    // No need to call notifyListeners here if init() is awaited before UI build
  }

  Future<void> setName(String newName) async {
    if (newName.length > 30) {
      _nameError = "Maximum 30 characters only";
    } else {
      _nameError = null; // Clear error
      _name = newName;
      await StorageService.setUserName(newName);
    }
    notifyListeners(); // Notify listeners to update UI with new name or error
  }

  // Method to dismiss the welcome message
  void dismissWelcomeMessage() {
    if (!_hasWelcomeMessageBeenDismissed) {
      _hasWelcomeMessageBeenDismissed = true;
      notifyListeners();
    }
  }
}