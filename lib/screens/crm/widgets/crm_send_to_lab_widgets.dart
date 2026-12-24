import 'package:flutter/material.dart';
import '../../../models/crm_models.dart';

// --- CRM Lab Test Catalog List ---
class CrmLabCatalogList extends StatelessWidget {
  final List<CrmLabTest> tests;
  final Set<String> selectedCodes;
  final ValueChanged<CrmLabTest> onToggleTest;

  const CrmLabCatalogList({
    super.key,
    required this.tests,
    required this.selectedCodes,
    required this.onToggleTest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: tests.length,
        separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
        itemBuilder: (context, index) {
          final t = tests[index];
          final selected = selectedCodes.contains(t.code);
          return CheckboxListTile(
            value: selected,
            activeColor: const Color(0xFF7C3AED),
            onChanged: (_) => onToggleTest(t),
            title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            subtitle: Text('${t.code} • ${t.sampleType}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            secondary: Text('₹${t.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          );
        },
      ),
    );
  }
}

// --- CRM Lab Referral Summary Card ---
class CrmLabReferralSummaryCard extends StatelessWidget {
  final List<CrmLabTest> selectedTests;
  final VoidCallback onSendToLab;

  const CrmLabReferralSummaryCard({
    super.key,
    required this.selectedTests,
    required this.onSendToLab,
  });

  @override
  Widget build(BuildContext context) {
    final total = selectedTests.fold<double>(0, (sum, t) => sum + t.price);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Lab Referral Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const Divider(height: 24),
          if (selectedTests.isEmpty)
            const Text('Select tests from the catalog to refer', style: TextStyle(fontSize: 13, color: Color(0xFF64748B)))
          else
            ...selectedTests.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(t.name, style: const TextStyle(fontSize: 13))),
                    Text('₹${t.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              Text('₹${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF7C3AED))),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: selectedTests.isEmpty ? null : onSendToLab,
              icon: const Icon(Icons.send, size: 16),
              label: const Text('Send to Lab'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
