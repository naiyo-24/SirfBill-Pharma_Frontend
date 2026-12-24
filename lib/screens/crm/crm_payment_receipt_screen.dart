import 'package:flutter/material.dart';
import '../../../models/crm_models.dart';
import '../../../utils/responsive.dart';
import 'widgets/crm_payment_receipt_widgets.dart';

class CrmPaymentReceiptScreen extends StatefulWidget {
  const CrmPaymentReceiptScreen({super.key});

  @override
  State<CrmPaymentReceiptScreen> createState() =>
      _CrmPaymentReceiptScreenState();
}

class _CrmPaymentReceiptScreenState extends State<CrmPaymentReceiptScreen> {
  final List<CrmReceiptItem> _items = [
    CrmReceiptItem(particulars: 'Doctor Consultation Fee', qty: 1, unitPrice: 500.00, amount: 500.00),
    CrmReceiptItem(particulars: 'Prescription Charge', qty: 1, unitPrice: 50.00, amount: 50.00),
  ];

  void _addItem() {
    setState(() {
      _items.add(CrmReceiptItem(particulars: 'Additional Service', qty: 1, unitPrice: 100.00, amount: 100.00));
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final itemsTable = CrmReceiptItemsTable(
      items: _items,
      onAddItem: _addItem,
      onRemoveItem: (i) => setState(() => _items.removeAt(i)),
    );
    final summaryCard = CrmReceiptSummaryCard(
      items: _items,
      onSaveReceipt: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment receipt saved')),
        );
      },
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Payment Receipt', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            const Text('Generate and print clinic consultation & service receipts', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
            const SizedBox(height: 20),
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: itemsTable),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: summaryCard),
                ],
              )
            else
              Column(children: [itemsTable, const SizedBox(height: 20), summaryCard]),
          ],
        ),
      ),
    );
  }
}
