import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/custom_button.dart';

class TimeSlotScreen extends StatefulWidget {
  final VoidCallback onProceedToReview;

  const TimeSlotScreen({super.key, required this.onProceedToReview});

  @override
  State<TimeSlotScreen> createState() => _TimeSlotScreenState();
}

class _TimeSlotScreenState extends State<TimeSlotScreen> {
  late DateTime _selectedPickupDate;
  late String _selectedPickupSlot;
  late DateTime _selectedDeliveryDate;
  late String _selectedDeliverySlot;

  @override
  void initState() {
    super.initState();
    final cart = Provider.of<CartProvider>(context, listen: false);
    _selectedPickupDate = cart.pickupDate;
    _selectedPickupSlot = cart.pickupTimeSlot;
    _selectedDeliveryDate = cart.deliveryDate;
    _selectedDeliverySlot = cart.deliveryTimeSlot;
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Schedule Pickup & Delivery',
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
            // Express 24h Delivery Switcher
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: cart.isExpressDelivery
                    ? AppColors.heroGradient
                    : null,
                color: cart.isExpressDelivery ? null : Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    color: cart.isExpressDelivery ? Colors.white : AppColors.accent,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Express 24-Hour Delivery',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: cart.isExpressDelivery ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Get your laundry cleaned & delivered back within 24 hours (+\$${AppConstants.expressDeliveryFee.toStringAsFixed(2)})',
                          style: TextStyle(
                            fontSize: 12,
                            color: cart.isExpressDelivery ? Colors.white.withOpacity(0.9) : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: cart.isExpressDelivery,
                    activeColor: Colors.white,
                    activeTrackColor: AppColors.secondary,
                    onChanged: (val) {
                      cart.setExpressDelivery(val);
                      if (val) {
                        // Adjust delivery date to 24h after pickup
                        setState(() {
                          _selectedDeliveryDate = _selectedPickupDate.add(const Duration(days: 1));
                        });
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // 1. PICKUP DATE & TIME SLOTS
            const Text(
              '1. Select Clothes Pick-Up Date',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildDatePickerRow(
              selectedDate: _selectedPickupDate,
              onDateSelected: (date) {
                setState(() {
                  _selectedPickupDate = date;
                  if (_selectedDeliveryDate.isBefore(_selectedPickupDate)) {
                    _selectedDeliveryDate = _selectedPickupDate.add(Duration(days: cart.isExpressDelivery ? 1 : 2));
                  }
                });
              },
            ),

            const SizedBox(height: 14),
            const Text(
              'Pick-Up Time Slot',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            _buildTimeSlotGrid(
              selectedSlot: _selectedPickupSlot,
              onSlotSelected: (slot) {
                setState(() {
                  _selectedPickupSlot = slot;
                });
              },
            ),

            const SizedBox(height: 28),

            // 2. DELIVERY DATE & TIME SLOTS
            const Text(
              '2. Select Clean Delivery Date',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildDatePickerRow(
              selectedDate: _selectedDeliveryDate,
              minDate: _selectedPickupDate.add(Duration(days: cart.isExpressDelivery ? 1 : 2)),
              onDateSelected: (date) {
                setState(() {
                  _selectedDeliveryDate = date;
                });
              },
            ),

            const SizedBox(height: 14),
            const Text(
              'Delivery Time Slot',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            _buildTimeSlotGrid(
              selectedSlot: _selectedDeliverySlot,
              onSlotSelected: (slot) {
                setState(() {
                  _selectedDeliverySlot = slot;
                });
              },
            ),

            const SizedBox(height: 32),

            CustomButton(
              text: 'Save Schedule & Continue',
              icon: Icons.arrow_forward_rounded,
              onPressed: () {
                cart.setPickupSchedule(_selectedPickupDate, _selectedPickupSlot);
                cart.setDeliverySchedule(_selectedDeliveryDate, _selectedDeliverySlot);
                widget.onProceedToReview();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePickerRow({
    required DateTime selectedDate,
    required Function(DateTime) onDateSelected,
    DateTime? minDate,
  }) {
    final start = minDate ?? DateTime.now();
    final dates = List.generate(7, (index) => start.add(Duration(days: index)));

    return SizedBox(
      height: 76,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        itemBuilder: (context, index) {
          final date = dates[index];
          final isSelected = isSameDay(selectedDate, date);

          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 70,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade300,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date).toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white.withOpacity(0.9) : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('dd').format(date),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSlotGrid({
    required String selectedSlot,
    required Function(String) onSlotSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppConstants.timeSlots.map((slot) {
        final isSelected = selectedSlot == slot;
        return GestureDetector(
          onTap: () => onSlotSelected(slot),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.secondary : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.secondary : Colors.grey.shade300,
              ),
            ),
            child: Text(
              slot,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
