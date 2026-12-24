import 'package:flutter/material.dart';
import '../../../models/crm_models.dart';
import '../../../utils/responsive.dart';
import 'widgets/crm_send_to_lab_widgets.dart';

class CrmSendToLabScreen extends StatefulWidget {
  const CrmSendToLabScreen({super.key});

  @override
  State<CrmSendToLabScreen> createState() => _CrmSendToLabScreenState();
}

class _CrmSendToLabScreenState extends State<CrmSendToLabScreen> {
  String _searchQuery = '';
  final Set<String> _selectedCodes = {};

  final List<CrmLabTest> _catalog = [
    CrmLabTest(name: 'Complete Blood Count (CBC)', code: 'CBC', sampleType: 'Whole Blood (EDTA)', price: 400.00),
    CrmLabTest(name: 'Blood Sugar (Fasting)', code: 'BSF', sampleType: 'Serum (Fasting)', price: 120.00),
    CrmLabTest(name: 'Blood Sugar (Post Prandial)', code: 'BSPP', sampleType: 'Serum (PP)', price: 120.00),
    CrmLabTest(name: 'HbA1c (Glycated Hemoglobin)', code: 'HBA1C', sampleType: 'Whole Blood (EDTA)', price: 450.00),
    CrmLabTest(name: 'Lipid Profile', code: 'LIPID', sampleType: 'Serum (Fasting)', price: 650.00),
    CrmLabTest(name: 'Liver Function Test (LFT)', code: 'LFT', sampleType: 'Serum', price: 600.00),
    CrmLabTest(name: 'Kidney Function Test (KFT)', code: 'KFT', sampleType: 'Serum', price: 600.00),
    CrmLabTest(name: 'Thyroid Profile (T3, T4, TSH)', code: 'TFT', sampleType: 'Serum', price: 550.00),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final filtered = _catalog.where((t) {
      final q = _searchQuery.toLowerCase();
      return q.isEmpty || t.name.toLowerCase().contains(q) || t.code.toLowerCase().contains(q);
    }).toList();
    final selectedTests = _catalog.where((t) => _selectedCodes.contains(t.code)).toList();

    final listWidget = CrmLabCatalogList(
      tests: filtered,
      selectedCodes: _selectedCodes,
      onToggleTest: (t) => setState(() {
        if (_selectedCodes.contains(t.code)) {
          _selectedCodes.remove(t.code);
        } else {
          _selectedCodes.add(t.code);
        }
      }),
    );

    final summaryWidget = CrmLabReferralSummaryCard(
      selectedTests: selectedTests,
      onSendToLab: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${selectedTests.length} test(s) referred to Lab')),
        );
        setState(() => _selectedCodes.clear());
      },
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Send to Lab', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            const Text('Select diagnostic tests to refer patients to the Lab module', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
            const SizedBox(height: 20),
            SizedBox(
              width: 300,
              height: 40,
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search lab tests...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: listWidget),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: summaryWidget),
                ],
              )
            else
              Column(children: [listWidget, const SizedBox(height: 20), summaryWidget]),
          ],
        ),
      ),
    );
  }
}
