class AppConstants {
  static const String appName = 'Komans Laundry';
  static const String currencySymbol = '\$';
  static const double taxRate = 0.05; // 5% GST/Tax
  static const double standardDeliveryFee = 3.99;
  static const double expressDeliveryFee = 7.99;
  static const double minOrderForFreeDelivery = 35.0;

  // Time Slots
  static const List<String> timeSlots = [
    '08:00 AM - 10:00 AM',
    '10:00 AM - 12:00 PM',
    '02:00 PM - 04:00 PM',
    '04:00 PM - 06:00 PM',
    '06:00 PM - 08:00 PM',
  ];

  // Default SMTP Settings for Email Simulation
  static const String defaultSmtpHost = 'smtp.gmail.com';
  static const int defaultSmtpPort = 587;
  static const String defaultSenderEmail = 'notifications@komanslaundry.com';
  static const String defaultSenderName = 'Komans Laundry Services';
}
