// lib/pages/invoice_view_page.dart

import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Template Imports
import 'package:business_manager_app/utils/business_helper.dart';
import 'package:business_manager_app/utils/pdf_templates.dart';

// Import Edit Page (Future use)
// import 'invoice_page.dart';

class InvoiceViewPage extends StatefulWidget {
  // StatefulWidget banaya
  final Map<String, dynamic> invoice;
  const InvoiceViewPage({super.key, required this.invoice});

  @override
  State<InvoiceViewPage> createState() => _InvoiceViewPageState();
}

class _InvoiceViewPageState extends State<InvoiceViewPage> {
  // State Class
  // Business info load karne ki zaroorat nahi UI ke liye is design mein

  // --- PDF Generation (Using Templates - Pehle Jaisa) ---
  Future<Uint8List> _generatePdfData() async {
    // (PDF ka code pehle jaisa hi hai)
    final pdf = pw.Document();
    final businessInfoData = await BusinessHelper.getBusinessInfo();
    final headerWidget = await buildPdfHeader(businessInfoData, "Tax Invoice");
    final footerWidget = await buildPdfFooter(businessInfoData);
    final invoice = widget.invoice;
    final customerDetails = invoice['customerDetails'] ?? {};
    final customerName =
        invoice['customer'] ?? customerDetails['name'] ?? 'N/A';
    final items = List<Map<String, dynamic>>.from(invoice['items'] ?? []);
    final charges =
        List<Map<String, dynamic>>.from(invoice['otherCharges'] ?? []);
    final terms = List<String>.from(invoice['terms'] ?? []);
    final pdfCurrency = businessInfoData.currency;
    final String invDate = invoice['invoiceDate'] ?? '';
    final String? dueDt = invoice['dueDate'];
    final String invNo = invoice['invoiceNo'] ?? '';
    final String poNo = invoice['poNo'] ?? '-';
    final String otherInfo = invoice['otherInfo'] ?? '';
    final double subtotal = (invoice['subtotal'] ?? 0.0);
    final double tax = (invoice['tax'] ?? 0.0);
    final double total = (invoice['total'] ?? 0.0);
    final double paidAmount = (invoice['paidAmount'] ?? 0.0);
    final double amountDue = total - paidAmount;
    String formattedInvDate = invDate;
    String? formattedDueDt;
    try {
      formattedInvDate =
          DateFormat('dd/MM/yyyy').format(DateTime.parse(invDate));
    } catch (_) {}
    try {
      if (dueDt != null)
        formattedDueDt = DateFormat('dd/MM/yyyy').format(DateTime.parse(dueDt));
    } catch (_) {}
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        header: (context) => headerWidget,
        footer: (context) => footerWidget,
        build: (context) => [
          pw.Row(/* Customer/Invoice Details */),
          pw.SizedBox(height: 25),
          _buildPdfTableHelper(items, charges, pdfCurrency),
          pw.SizedBox(height: 20),
          pw.Align(/* Totals */),
          pw.SizedBox(height: 30),
          if (terms.isNotEmpty) ...[/* Terms */],
        ],
      ),
    );
    return pdf.save();
  }

  // PDF Table Helper (Pehle Jaisa)
  pw.Widget _buildPdfTableHelper(List<Map<String, dynamic>> products,
      List<Map<String, dynamic>> charges, String currency) {
    final headers = [
      '#',
      'DESCRIPTION',
      'QTY',
      'PRICE',
      'TAXABLE\nAMOUNT',
      'TAX\nRATE',
      'TAX\nAMOUNT',
      'TOTAL'
    ];
    int i = 1;
    double totalTaxableAmount = 0;
    double totalTaxAmount = 0;
    final data = products.map((p) {
      double price = p['price'] ?? 0.0;
      int qty = p['quantity'] ?? 1;
      double taxPercent = p['tax'] ?? 0.0;
      double taxableAmount = price * qty;
      double taxAmount = taxableAmount * taxPercent / 100;
      double total = taxableAmount + taxAmount;
      totalTaxableAmount += taxableAmount;
      totalTaxAmount += taxAmount;
      return [
        (i++).toString(),
        p['name'] ?? '',
        qty.toString(),
        "$currency ${price.toStringAsFixed(2)}",
        "$currency ${taxableAmount.toStringAsFixed(2)}",
        "${taxPercent.toStringAsFixed(1)}%",
        "$currency ${taxAmount.toStringAsFixed(2)}",
        "$currency ${total.toStringAsFixed(2)}"
      ];
    }).toList();
    for (var o in charges) {
      double amount = o['amount'] ?? 0.0;
      double taxPercent = o['isTaxable'] ? 18.0 : 0.0;
      double taxAmount = o['isTaxable'] ? amount * 0.18 : 0.0;
      double total = amount + taxAmount;
      totalTaxableAmount += amount;
      totalTaxAmount += taxAmount;
      data.add([
        '',
        o['label'],
        '1',
        "$currency ${amount.toStringAsFixed(2)}",
        "$currency ${amount.toStringAsFixed(2)}",
        "${taxPercent.toStringAsFixed(1)}%",
        "$currency ${taxAmount.toStringAsFixed(2)}",
        "$currency ${total.toStringAsFixed(2)}"
      ]);
    }
    return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Table.fromTextArray(
            headers: headers,
            data: data,
            border: pw.TableBorder.all(color: PdfColors.black, width: 0.5),
            headerStyle:
                pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
            cellStyle: const pw.TextStyle(fontSize: 8),
            headerAlignment: pw.Alignment.center,
            cellAlignments: {
              0: pw.Alignment.center,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.center,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.center,
              6: pw.Alignment.centerRight,
              7: pw.Alignment.centerRight,
            },
            columnWidths: {
              0: const pw.FixedColumnWidth(18),
              1: const pw.FlexColumnWidth(2.5),
              2: const pw.FixedColumnWidth(25),
              3: const pw.FixedColumnWidth(50),
              4: const pw.FixedColumnWidth(55),
              5: const pw.FixedColumnWidth(30),
              6: const pw.FixedColumnWidth(50),
              7: const pw.FixedColumnWidth(55),
            },
          ),
          pw.SizedBox(height: 5),
          pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Container(
                  width: 245,
                  child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text("TOTAL",
                            style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold, fontSize: 9)),
                        pw.Text(
                            "$currency ${totalTaxableAmount.toStringAsFixed(2)}",
                            style: pw.TextStyle(fontSize: 9)),
                        pw.Text(""),
                        pw.Text(
                            "$currency ${totalTaxAmount.toStringAsFixed(2)}",
                            style: pw.TextStyle(fontSize: 9)),
                        pw.Text(
                            "$currency ${(totalTaxableAmount + totalTaxAmount).toStringAsFixed(2)}",
                            style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold, fontSize: 9)),
                      ])))
        ]);
  }

  // --- Actions ---
  Future<void> _generateAndSharePDF() async {
    try {
      final pdfData = await _generatePdfData();
      final tempDir = await getTemporaryDirectory();
      final file =
          File("${tempDir.path}/invoice_${widget.invoice['invoiceNo']}.pdf");
      await file.writeAsBytes(pdfData);
      // await Printing.layoutPdf(onLayout: (format) async => pdfData); // Preview hata diya, direct share
      await Share.shareXFiles([XFile(file.path)],
          text:
              "Invoice #${widget.invoice['invoiceNo']}\nCustomer: ${widget.invoice['customer']}");
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
    }
  }

  void _editInvoice() {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Edit Invoice Coming Soon")));
  }

  void _addPayment() {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Add Payment / Status Coming Soon")));
  }

  Future<void> _deleteInvoice() async {
    bool confirm = await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Delete Invoice"),
            content: const Text("Are you sure?"),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text("Cancel")),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text("Delete",
                      style: TextStyle(color: Colors.red))),
            ],
          ),
        ) ??
        false;
    if (confirm) {
      final prefs = await SharedPreferences.getInstance();
      String? data = prefs.getString('invoices');
      if (data == null) return;
      List<Map<String, dynamic>> invoices =
          List<Map<String, dynamic>>.from(json.decode(data));
      String invNumberToDelete = widget.invoice['invoiceNo'] ?? '';
      invoices
          .removeWhere((inv) => (inv['invoiceNo'] ?? '') == invNumberToDelete);
      await prefs.setString('invoices', json.encode(invoices));
      if (mounted) Navigator.pop(context, true);
    }
  }

  void _updateStatus() {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Update Status Coming Soon")));
  }

  // --- UI Build (✅ NEW LAYOUT - Like Make Invoice Page) ---
  @override
  Widget build(BuildContext context) {
    final invoice = widget.invoice;
    final customerName = invoice['customer'] ?? 'N/A';
    final items = List<Map<String, dynamic>>.from(invoice['items'] ?? []);
    final charges =
        List<Map<String, dynamic>>.from(invoice['otherCharges'] ?? []);
    final terms = List<String>.from(invoice['terms'] ?? []);
    final currency = invoice['currency'] ?? 'Rs';
    final totalTax = (invoice['tax'] ?? 0.0);
    final totalAmount = (invoice['total'] ?? 0.0);
    final paidAmount = (invoice['paidAmount'] ?? 0.0);
    final amountDue = totalAmount - paidAmount;
    final otherInfo = invoice['otherInfo'] ?? '';
    final poNo = invoice['poNo'] ?? '-';
    String formattedDate = invoice['invoiceDate'] ?? '-';
    try {
      formattedDate = DateFormat('dd/MM/yyyy')
          .format(DateTime.parse(invoice['invoiceDate']));
    } catch (_) {}
    String? formattedDueDate;
    try {
      if (invoice['dueDate'] != null)
        formattedDueDate =
            DateFormat('dd/MM/yyyy').format(DateTime.parse(invoice['dueDate']));
    } catch (_) {}

    return Scaffold(
      appBar: AppBar(
        title: Text("Invoice Detail #${invoice['invoiceNo']}"),
        backgroundColor: Colors.black, // Match style
        foregroundColor: Colors.white,
        elevation: 1,
        actions: [
          // Edit Button in AppBar (Optional)
          // IconButton(icon: Icon(Icons.edit_outlined), tooltip: "Edit", onPressed: _editInvoice),
          IconButton(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              tooltip: "View/Share PDF",
              onPressed: _generateAndSharePDF),
        ],
      ),
      backgroundColor: Colors.white, // Match style
      bottomNavigationBar: _buildBottomBar(
          context, totalTax, amountDue, currency), // Pass data to bottom bar

      body: ListView(
        // Use ListView for scrolling
        padding: const EdgeInsets.only(bottom: 100), // Space for bottom bar
        children: [
          // Top Info
          _buildTopInfo(formattedDate, invoice['invoiceNo'] ?? '',
              formattedDueDate, poNo, otherInfo),
          const Divider(),

          // Customer
          _buildSectionCard(
              title: "BILL TO (CUSTOMER)",
              details: customerName,
              icon: Icons.person_outline // Add icon
              ),

          // Products
          _buildSectionCard(
            title: "PRODUCTS",
            details: "${items.length} items",
            icon: Icons.list_alt_outlined, // Add icon
            // Optionally add a widget here to show items briefly, or navigate to a dedicated item list page
            child: _buildItemList(items, currency), // Show items directly
          ),

          // Other Charges
          if (charges.isNotEmpty) // Only show if charges exist
            _buildSectionCard(
              title: "OTHER CHARGES",
              details: "${charges.length} charges",
              icon: Icons.add_circle_outline, // Add icon
              child:
                  _buildChargesList(charges, currency), // Show charges directly
            ),

          // Terms & Conditions
          if (terms.isNotEmpty) // Only show if terms exist
            _buildSectionCard(
              title: "TERMS & CONDITIONS",
              details: "${terms.length} terms",
              icon: Icons.article_outlined, // Add icon
              child: _buildTermsList(terms), // Show terms directly
            ),

          // Paid Info
          if (paidAmount > 0) // Only show if paid
            _buildSectionCard(
                title: "PAID INFO",
                details:
                    "$currency${paidAmount.toStringAsFixed(2)} Received via ${invoice['paymentMode'] ?? 'N/A'}",
                icon: Icons.check_circle_outline, // Add icon
                color: Colors.green.shade50 // Light green background
                ),
        ],
      ),
    );
  }

  // --- Helper Widgets (NEW UI ke liye) ---

  Widget _buildTopInfo(String invDate, String invNo, String? dueDate,
      String poNo, String otherInfo) {
    // Similar to Make Invoice, but displaying data
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Invoice Date", style: TextStyle(color: Colors.grey[600])),
              Text(invDate,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text("Invoice No", style: TextStyle(color: Colors.grey[600])),
              Text(invNo,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ]),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Due Date", style: TextStyle(color: Colors.grey[600])),
              Text(dueDate ?? '-',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text("PO No", style: TextStyle(color: Colors.grey[600])),
              Text(poNo,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ]),
          ]),
          if (otherInfo.isNotEmpty) ...[
            // Only show if info exists
            const SizedBox(height: 16),
            Text("Other Info:",
                style: TextStyle(color: Colors.grey[600], fontSize: 14)),
            Text(otherInfo),
          ]
        ],
      ),
    );
  }

  // Updated Section Card to optionally show child content
  Widget _buildSectionCard(
      {required String title,
      String? details,
      IconData? icon,
      Widget? child,
      Color? color}) {
    return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: color ?? Colors.grey[100],
            borderRadius: BorderRadius.circular(12)),
        child: Column(
          // Use Column to stack title and child
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
                // Row for Title and Icon
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w600)),
                        if (details != null && details.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(details,
                              style: const TextStyle(
                                  color: Colors.black54, fontSize: 15)),
                        ]
                      ])),
                  if (icon != null) Icon(icon, color: Colors.black45, size: 28),
                ]),
            if (child != null) ...[
              // Display child content if provided
              const Divider(height: 20),
              child,
            ]
          ],
        ));
  }

  // Helper to build Item List inside card
  Widget _buildItemList(List<Map<String, dynamic>> items, String currency) {
    return Column(
      children: items.map((item) {
        final name = item['name'] ?? 'Unnamed';
        final qty = item['quantity'] ?? 0;
        final price = item['price'] ?? 0.0;
        final itemTotal = (price * qty) * (1 + (item['tax'] ?? 0.0) / 100);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text("$qty x $name")),
              Text("$currency ${itemTotal.toStringAsFixed(2)}"),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Helper to build Charges List inside card
  Widget _buildChargesList(
      List<Map<String, dynamic>> charges, String currency) {
    return Column(
      children: charges.map((charge) {
        final label = charge['label'] ?? 'Charge';
        final amount = charge['amount'] ?? 0.0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(label)),
              Text("$currency ${amount.toStringAsFixed(2)}"),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Helper to build Terms List inside card
  Widget _buildTermsList(List<String> terms) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: terms
          .map((term) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Text("• $term"),
              ))
          .toList(),
    );
  }

  // Helper widget for the bottom bar (✅ Updated for View Page)
  Widget _buildBottomBar(BuildContext context, double totalTax,
      double amountDue, String currency) {
    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 30),
      decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2)
          ]),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(
            child: Row(children: [
          Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Total TAX",
                    style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                Text("$currency${totalTax.toStringAsFixed(2)}",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
              ]),
          const SizedBox(width: 20),
          Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Amount Due",
                    style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                Text("$currency${amountDue.toStringAsFixed(2)}",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
              ]),
        ])),
        // Actions Buttons (Simplified for View)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                tooltip: "Edit",
                onPressed: _editInvoice),
            IconButton(
                icon: const Icon(Icons.share_outlined, color: Colors.white),
                tooltip: "Share",
                onPressed: _generateAndSharePDF),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert,
                  color: Colors.white), // Use vertical dots
              onSelected: (value) {
                if (value == 'delete') {
                  _deleteInvoice();
                } else if (value == 'status') {
                  _updateStatus();
                } else if (value == 'payment') {
                  _addPayment();
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'payment',
                  child: ListTile(
                      leading: Icon(Icons.payment), title: Text('Add Payment')),
                ),
                const PopupMenuItem<String>(
                  value: 'status',
                  child: ListTile(
                      leading: Icon(Icons.check_circle_outline),
                      title: Text('Update Status')),
                ),
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: ListTile(
                      leading: Icon(Icons.delete_outline, color: Colors.red),
                      title: Text('Delete')),
                ),
              ],
            ),
          ],
        )
      ]),
    );
  }

  // Bottom Action Bar (pehle wala, isay remove kar dain gey ya comment)
  /* Widget _buildOldBottomActionBar() { ... } */
  // Action Button Helper (pehle wala, isay remove kar dain gey ya comment)
  /* Widget _buildActionButton(...) { ... } */
}
