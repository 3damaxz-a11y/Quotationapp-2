// lib/pages/quotation_settings_page.dart

import 'package:flutter/material.dart'; // ✅ YEH LINE ERROR KO THEEK KAREGI
import 'package:shared_preferences/shared_preferences.dart';

class QuotationSettingsPage extends StatefulWidget {
  const QuotationSettingsPage({super.key});

  @override
  State<QuotationSettingsPage> createState() => _QuotationSettingsPageState();
}

class _QuotationSettingsPageState extends State<QuotationSettingsPage> {
  // Controllers
  final TextEditingController _prefixController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _topMessageController = TextEditingController();
  final TextEditingController _bottomMessageController =
      TextEditingController();

  // Variables
  String _discountDisplay = "No Discount";
  String _taxDisplay = "Per Item";
  bool _hsnDisplay = false;
  bool _bankInfoDisplay = false;
  bool _signatureDisplay = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _prefixController.dispose();
    _serialController.dispose();
    _topMessageController.dispose();
    _bottomMessageController.dispose();
    super.dispose();
  }

  // Load settings
  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _prefixController.text = prefs.getString('quotationPrefix') ?? 'Quote-';
      _serialController.text =
          (prefs.getInt('lastQuotationNo') ?? 1000).toString();
      _discountDisplay =
          prefs.getString('quotationDiscountDisplay') ?? 'No Discount';
      _taxDisplay = prefs.getString('quotationTaxDisplay') ?? 'Per Item';
      _hsnDisplay = prefs.getBool('quotationHsnDisplay') ?? false;
      _topMessageController.text = prefs.getString('quotationTopMessage') ??
          'Dear Sir/Mam,\nThank you for your valuable inquiry. We are pleased to quote as below:';
      _bottomMessageController.text =
          prefs.getString('quotationBottomMessage') ??
              'We hope you find our offer to be in line with your requirement.';
      _bankInfoDisplay = prefs.getBool('quotationBankInfoDisplay') ?? false;
      _signatureDisplay = prefs.getBool('quotationSignatureDisplay') ?? true;
      _isLoading = false;
    });
  }

  // Save settings
  Future<void> _saveSettings() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quotationPrefix', _prefixController.text);
    await prefs.setString('quotationDiscountDisplay', _discountDisplay);
    await prefs.setString('quotationTaxDisplay', _taxDisplay);
    await prefs.setBool('quotationHsnDisplay', _hsnDisplay);
    await prefs.setString('quotationTopMessage', _topMessageController.text);
    await prefs.setString(
        'quotationBottomMessage', _bottomMessageController.text);
    await prefs.setBool('quotationBankInfoDisplay', _bankInfoDisplay);
    await prefs.setBool('quotationSignatureDisplay', _signatureDisplay);
    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Quotation settings updated!')),
      );
    }
  }

  // Helper widget
  Widget _buildSettingItem(
      {required IconData icon,
      required String title,
      required Widget child,
      VoidCallback? onTap}) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading:
            Icon(icon, color: Colors.grey[700]), // ✅ Colors.grey ab kaam karega
        title: Text(title,
            style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600])), // ✅ Colors.grey ab kaam karega
        subtitle:
            Padding(padding: const EdgeInsets.only(top: 4.0), child: child),
        onTap: onTap,
      ),
    );
  }

  // Helper for TextField
  Widget _buildTextField(TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      decoration: const InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
      ),
    );
  }

  // Helper for Dropdown
  Widget _buildDropdown(String currentValue, List<String> options,
      ValueChanged<String?> onChanged) {
    return DropdownButton<String>(
      value: currentValue,
      items: options.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        );
      }).toList(),
      onChanged: onChanged,
      isExpanded: true,
      underline: Container(),
      icon: const Icon(Icons.arrow_drop_down),
    );
  }

  // Helper for Switch
  Widget _buildSwitch(
      String title, bool currentValue, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        Switch(
          value: currentValue,
          onChanged: onChanged,
          activeColor: Colors.black,
        ),
      ],
    ); // ✅ Colors.black ab kaam karega
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // ✅ Colors.grey ab kaam karega
      appBar: AppBar(
        title: const Text('Quotation Settings'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ), // ✅ Colors ab kaam karega
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _saveSettings,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Update',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ), // ✅ Colors ab kaam karega
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _buildSettingItem(
                  icon: Icons.label_outline,
                  title: 'Number Prefix',
                  child: _buildTextField(_prefixController),
                ),
                _buildSettingItem(
                  icon: Icons.format_list_numbered,
                  title: 'Serial Number',
                  child: _buildTextField(_serialController,
                      keyboardType: TextInputType.number),
                ),
                _buildSettingItem(
                  icon: Icons.discount_outlined,
                  title: 'Discount Display',
                  child: _buildDropdown(
                      _discountDisplay, ['No Discount', 'Per Item', 'Total'],
                      (value) {
                    if (value != null) setState(() => _discountDisplay = value);
                  }),
                ),
                _buildSettingItem(
                  icon: Icons.price_change_outlined,
                  title: 'TAX Display',
                  child: _buildDropdown(_taxDisplay, ['Per Item', 'Total'],
                      (value) {
                    if (value != null) setState(() => _taxDisplay = value);
                  }),
                ),
                _buildSettingItem(
                  icon: Icons.qr_code_scanner,
                  title: 'Product HSN Display',
                  child: _buildSwitch(_hsnDisplay ? 'Yes' : 'No', _hsnDisplay,
                      (value) {
                    setState(() => _hsnDisplay = value);
                  }),
                ),
                _buildSettingItem(
                  icon: Icons.message_outlined,
                  title: 'Quotation Top Message',
                  child: _buildTextField(_topMessageController, maxLines: 3),
                ),
                _buildSettingItem(
                  icon: Icons.notes_outlined,
                  title: 'Quotation Bottom Message',
                  child: _buildTextField(_bottomMessageController, maxLines: 3),
                ),
                _buildSettingItem(
                  icon: Icons.account_balance_outlined,
                  title: 'Payment Instruction - Bank Information Display',
                  child: _buildSwitch(
                      _bankInfoDisplay ? 'Yes' : 'No', _bankInfoDisplay,
                      (value) {
                    setState(() => _bankInfoDisplay = value);
                  }),
                ),
                _buildSettingItem(
                  icon: Icons.edit_outlined,
                  title: 'Signature Display',
                  child: _buildSwitch(
                      _signatureDisplay ? 'Yes' : 'No', _signatureDisplay,
                      (value) {
                    setState(() => _signatureDisplay = value);
                  }),
                ),
                const SizedBox(height: 20),
              ],
            ),
    );
  }
}
