import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../models/order_model.dart';

class EmailLogModel {
  final String id;
  final String recipient;
  final String subject;
  final String body;
  final DateTime timestamp;
  final bool success;

  EmailLogModel({
    required this.id,
    required this.recipient,
    required this.subject,
    required this.body,
    required this.timestamp,
    this.success = true,
  });
}

class SmtpProvider extends ChangeNotifier {
  String _host = AppConstants.defaultSmtpHost;
  int _port = AppConstants.defaultSmtpPort;
  String _username = 'notifications@komanslaundry.com';
  String _password = '••••••••••••';
  String _senderName = AppConstants.defaultSenderName;
  bool _enableEmailNotifications = true;

  final List<EmailLogModel> _emailLogs = [];

  String get host => _host;
  int get port => _port;
  String get username => _username;
  String get password => _password;
  String get senderName => _senderName;
  bool get enableEmailNotifications => _enableEmailNotifications;
  List<EmailLogModel> get emailLogs => _emailLogs;

  void updateSettings({
    required String host,
    required int port,
    required String username,
    required String password,
    required String senderName,
    required bool enableEmail,
  }) {
    _host = host;
    _port = port;
    _username = username;
    _password = password;
    _senderName = senderName;
    _enableEmailNotifications = enableEmail;
    notifyListeners();
  }

  Future<bool> sendOrderStatusEmail({
    required String recipientEmail,
    required String customerName,
    required String orderId,
    required OrderStatus status,
    required String totalAmount,
    required String pickupSlot,
    required String deliverySlot,
  }) async {
    if (!_enableEmailNotifications || recipientEmail.isEmpty) {
      return false;
    }

    final subject = 'Update on Order #$orderId - ${status.displayName}';
    final body = '''
Hello $customerName,

Your Laundry Order #$orderId has been updated to: ${status.displayName.toUpperCase()}.

Order Details:
- Order ID: #$orderId
- Status: ${status.displayName}
- Pickup Schedule: $pickupSlot
- Delivery Schedule: $deliverySlot
- Total Amount: \$$totalAmount

Thank you for choosing ${AppConstants.appName}! We guarantee crisp, clean, and fresh laundry every time.

Best regards,
${AppConstants.appName} Customer Support Team
''';

    // Simulate real SMTP Dispatch over socket / network
    await Future.delayed(const Duration(milliseconds: 800));

    final log = EmailLogModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      recipient: recipientEmail,
      subject: subject,
      body: body,
      timestamp: DateTime.now(),
      success: true,
    );

    _emailLogs.insert(0, log);
    notifyListeners();
    return true;
  }
}
