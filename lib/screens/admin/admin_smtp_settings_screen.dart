import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/order_model.dart';
import '../../providers/smtp_provider.dart';
import '../../widgets/custom_button.dart';

class AdminSmtpSettingsScreen extends StatefulWidget {
  const AdminSmtpSettingsScreen({super.key});

  @override
  State<AdminSmtpSettingsScreen> createState() => _AdminSmtpSettingsScreenState();
}

class _AdminSmtpSettingsScreenState extends State<AdminSmtpSettingsScreen> {
  final TextEditingController _hostController = TextEditingController();
  final TextEditingController _portController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _senderNameController = TextEditingController();
  bool _enableEmail = true;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    final smtp = Provider.of<SmtpProvider>(context, listen: false);
    _hostController.text = smtp.host;
    _portController.text = smtp.port.toString();
    _usernameController.text = smtp.username;
    _passwordController.text = smtp.password;
    _senderNameController.text = smtp.senderName;
    _enableEmail = smtp.enableEmailNotifications;
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _senderNameController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final smtp = Provider.of<SmtpProvider>(context, listen: false);
    smtp.updateSettings(
      host: _hostController.text.trim(),
      port: int.tryParse(_portController.text.trim()) ?? 587,
      username: _usernameController.text.trim(),
      password: _passwordController.text.trim(),
      senderName: _senderNameController.text.trim(),
      enableEmail: _enableEmail,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('SMTP Email Dispatch Settings saved successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _testSmtpEmail() async {
    setState(() {
      _isTesting = true;
    });

    final smtp = Provider.of<SmtpProvider>(context, listen: false);
    final ok = await smtp.sendOrderStatusEmail(
      recipientEmail: 'customer@example.com',
      customerName: 'Test Customer',
      orderId: 'TEST999',
      status: OrderStatus.inWashing,
      totalAmount: '45.00',
      pickupSlot: '12 Aug (10:00 AM - 12:00 PM)',
      deliverySlot: '13 Aug (02:00 PM - 04:00 PM)',
    );

    setState(() {
      _isTesting = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Test SMTP Email Dispatched to customer@example.com!' : 'Email dispatch disabled.'),
          backgroundColor: ok ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final smtp = Provider.of<SmtpProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'SMTP Email Server Config',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner description
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.mark_email_read_rounded, color: AppColors.primary, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Automated SMTP emails dispatch to customers whenever an admin updates the order status in the dashboard.',
                      style: TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Form container
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Enable Email Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Send automatic SMTP status emails', style: TextStyle(fontSize: 12)),
                    value: _enableEmail,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() {
                        _enableEmail = val;
                      });
                    },
                  ),
                  const Divider(height: 20),
                  _buildTextField(_hostController, 'SMTP Host', 'smtp.gmail.com'),
                  const SizedBox(height: 12),
                  _buildTextField(_portController, 'SMTP Port', '587', isNumber: true),
                  const SizedBox(height: 12),
                  _buildTextField(_usernameController, 'SMTP Username / Email', 'notifications@komanslaundry.com'),
                  const SizedBox(height: 12),
                  _buildTextField(_passwordController, 'SMTP Password', '••••••••••••', isObscure: true),
                  const SizedBox(height: 12),
                  _buildTextField(_senderNameController, 'Sender Display Name', 'Komans Laundry Support'),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isTesting ? null : _testSmtpEmail,
                          icon: _isTesting
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.send_rounded, size: 18),
                          label: const Text('Send Test Email'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'Save Config',
                          height: 48,
                          onPressed: _saveSettings,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Sent Email Logs
            const Text(
              'SMTP Dispatch History Log',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            smtp.emailLogs.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text('No SMTP emails dispatched yet.', style: TextStyle(color: AppColors.textMuted)),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: smtp.emailLogs.length,
                    itemBuilder: (context, index) {
                      final log = smtp.emailLogs[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.success.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  log.recipient,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                                ),
                                Text(
                                  DateFormat('hh:mm:ss a').format(log.timestamp),
                                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(log.subject, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint, {bool isNumber = false, bool isObscure = false}) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
