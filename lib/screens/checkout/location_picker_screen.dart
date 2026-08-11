import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/address_model.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/custom_button.dart';

class LocationPickerScreen extends StatefulWidget {
  final VoidCallback onAddressSaved;

  const LocationPickerScreen({super.key, required this.onAddressSaved});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final TextEditingController _buildingController = TextEditingController(text: 'Apt 4B, Grand Horizon');
  final TextEditingController _streetController = TextEditingController(text: '742 Evergreen Terrace');
  final TextEditingController _areaController = TextEditingController(text: 'Downtown Core');
  final TextEditingController _cityController = TextEditingController(text: 'San Francisco');
  final TextEditingController _postalController = TextEditingController(text: '94102');
  final TextEditingController _phoneController = TextEditingController(text: '+1 555-234-5678');
  
  String _selectedLabel = 'Home';
  bool _isLocating = false;

  @override
  void dispose() {
    _buildingController.dispose();
    _streetController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _simulateGpsLocate() async {
    setState(() {
      _isLocating = true;
    });

    await Future.delayed(const Duration(milliseconds: 1000));

    setState(() {
      _isLocating = false;
      _buildingController.text = 'Suite 12A, Tech Center';
      _streetController.text = 'Market Street & 4th St';
      _areaController.text = 'Financial District';
      _cityController.text = 'San Francisco';
      _postalController.text = '94103';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GPS Pin located! Address updated from current location.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _saveAddress() {
    if (_streetController.text.trim().isEmpty || _cityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter street and city address.')),
      );
      return;
    }

    final newAddr = AddressModel(
      id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
      label: _selectedLabel,
      building: _buildingController.text.trim(),
      street: _streetController.text.trim(),
      area: _areaController.text.trim(),
      city: _cityController.text.trim(),
      postalCode: _postalController.text.trim(),
      phone: _phoneController.text.trim(),
      latitude: 37.7749,
      longitude: -122.4194,
      isDefault: true,
    );

    final cart = Provider.of<CartProvider>(context, listen: false);
    cart.setAddress(newAddr);
    widget.onAddressSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Select Pick-Up Location (GPS)',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Interactive GPS Map Simulation Box
            Container(
              height: 220,
              width: double.infinity,
              color: Colors.blueGrey[100],
              child: Stack(
                children: [
                  // Map background placeholder graph pattern
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade100, Colors.teal.shade50],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.map_rounded,
                        size: 140,
                        color: AppColors.primary.withOpacity(0.15),
                      ),
                    ),
                  ),

                  // Map pin marker in center
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.textPrimary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Pick-Up Location',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Icon(
                          Icons.location_on_rounded,
                          size: 48,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  ),

                  // Auto Locate GPS Button
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: FloatingActionButton.extended(
                      onPressed: _isLocating ? null : _simulateGpsLocate,
                      backgroundColor: Colors.white,
                      elevation: 4,
                      icon: _isLocating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location_rounded, color: AppColors.primary),
                      label: Text(
                        _isLocating ? 'Locating...' : 'Use Current GPS',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Form container
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Address Type Tag',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Home', 'Office', 'Other'].map((label) {
                      final isSelected = _selectedLabel == label;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _selectedLabel = label;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(_buildingController, 'Flat / Building / House No.'),
                  const SizedBox(height: 12),
                  _buildTextField(_streetController, 'Street Address & Landmark'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_areaController, 'Area / Neighborhood')),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(_cityController, 'City')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_postalController, 'Postal Code', isNumber: true)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(_phoneController, 'Contact Phone', isNumber: true)),
                    ],
                  ),

                  const SizedBox(height: 24),

                  CustomButton(
                    text: 'Confirm Pick-Up Address',
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: _saveAddress,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.phone : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }
}
