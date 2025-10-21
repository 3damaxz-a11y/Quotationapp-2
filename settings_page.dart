// lib/pages/settings_page.dart

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:business_manager_app/pages/Business_Info_Page.dart';

// ✅ Naya Import Path
import 'setting/quotation_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  // 🔹 Section Title Widget
  Widget buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[200],
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black87,
          fontSize: 15,
        ),
      ),
    );
  }

  // 🔹 Individual Setting Item Widget
  Widget buildSettingItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.black87),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: ListView(
        children: [
          // ===== Account Section =====
          buildSectionTitle("Account"),

          buildSettingItem(
            icon: Icons.person,
            title: "Profile",
            onTap: () {
              // TODO: Navigate to profile_settings_page.dart
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Profile Page Coming Soon")));
            },
          ),

          // Business Info Navigation
          buildSettingItem(
            icon: Icons.business,
            title: "Business Info",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BusinessInfoPage(),
                ),
              );
            },
          ),

          buildSettingItem(
            icon: Icons.bookmark,
            title: "Subscription",
            onTap: () {
              // TODO: Navigate to subscription_page.dart
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Subscription Page Coming Soon")));
            },
          ),

          buildSettingItem(
            icon: Icons.logout,
            title: "Logout",
            onTap: () {},
          ),

          // ===== Document Settings =====
          buildSectionTitle("Document Settings"),

          // ✅ UPDATED Navigation Path
          buildSettingItem(
            icon: Icons.build, // Aap Icon change kar sakte hain
            title: "Quotation Settings",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const QuotationSettingsPage(), // Use the imported page
                ),
              );
            },
          ),
          buildSettingItem(
            icon: Icons.receipt_long,
            title: "Invoice Settings",
            onTap: () {
              // TODO: Navigate to invoice_settings_page.dart
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Invoice Settings Coming Soon")));
            },
          ),
          buildSettingItem(
            icon: Icons.shopping_cart,
            title: "Purchase Order Settings",
            onTap: () {
              // TODO: Navigate to purchase_order_settings_page.dart
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("PO Settings Coming Soon")));
            },
          ),
          buildSettingItem(
            icon: Icons.request_quote,
            title: "Proforma Invoice Settings",
            onTap: () {
              // TODO: Navigate to proforma_invoice_settings_page.dart
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Proforma Settings Coming Soon")));
            },
          ),
          buildSettingItem(
            icon: Icons.local_shipping,
            title: "Delivery Note Settings",
            onTap: () {
              // TODO: Navigate to delivery_note_settings_page.dart
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Delivery Note Settings Coming Soon")));
            },
          ),
          buildSettingItem(
            icon: Icons.receipt,
            title: "Receipt Settings",
            onTap: () {
              // TODO: Navigate to receipt_settings_page.dart
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Receipt Settings Coming Soon")));
            },
          ),
          buildSettingItem(
            icon: Icons.settings_applications,
            title: "Column Heading (TAX, HSN, Other Charges)",
            onTap: () {
              // TODO: Navigate to column_heading_settings_page.dart
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Column Settings Coming Soon")));
            },
          ),
          buildSettingItem(
            icon: Icons.date_range,
            title: "Date & Currency Settings",
            onTap: () {
              // TODO: Navigate to date_currency_settings_page.dart
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Date/Currency Settings Coming Soon")));
            },
          ),
          buildSettingItem(
            icon: Icons.bar_chart,
            title: "Download Reports & Statements",
            onTap: () {
              // TODO: Navigate to download_reports_page.dart
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Reports Coming Soon")));
            },
          ),
          buildSettingItem(
            icon: Icons.insert_page_break,
            title: "Header Footer Template",
            onTap: () {
              // TODO: Navigate to header_footer_template_page.dart
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Header/Footer Template Coming Soon")));
            },
          ),

          // ===== Support Section =====
          buildSectionTitle("Support"),

          buildSettingItem(
            icon: Icons.contact_mail,
            title: "Contact Us",
            onTap: () {},
          ),
          buildSettingItem(
            icon: FontAwesomeIcons.whatsapp,
            title: "Chat With Support Team",
            iconColor: Colors.green,
            onTap: () {},
          ),
          buildSettingItem(
            icon: Icons.star_rate,
            title: "Rate Us",
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
