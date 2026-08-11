import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isGuest = true;
  String _phoneNumber = '';
  String _userName = 'Guest User';
  String _userEmail = 'customer@example.com';
  String _verificationId = '';
  bool _isLoading = false;

  bool get isLoggedIn => _isLoggedIn;
  bool get isGuest => _isGuest;
  String get phoneNumber => _phoneNumber;
  String get userName => _userName;
  String get userEmail => _userEmail;
  bool get isLoading => _isLoading;

  void skipToGuest() {
    _isLoggedIn = false;
    _isGuest = true;
    _userName = 'Guest User';
    _phoneNumber = '+1 555-0199';
    _userEmail = 'guest@laundryservice.com';
    notifyListeners();
  }

  Future<bool> sendOtp(String phone) async {
    _isLoading = true;
    notifyListeners();
    
    // Simulate network delay for Phone Authentication
    await Future.delayed(const Duration(milliseconds: 1200));
    _phoneNumber = phone;
    _verificationId = '123456'; // Default demo OTP code
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> verifyOtp(String otp) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1000));
    if (otp == _verificationId || otp == '123456' || otp.length == 6) {
      _isLoggedIn = true;
      _isGuest = false;
      _userName = 'Alex Morgan';
      _userEmail = 'alex.morgan@example.com';
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void updateProfile({required String name, required String email, required String phone}) {
    _userName = name;
    _userEmail = email;
    _phoneNumber = phone;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _isGuest = true;
    _userName = 'Guest User';
    _phoneNumber = '';
    notifyListeners();
  }
}
