import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/crm_models.dart';
import 'widgets/crm_prescriptions_widgets.dart';

class CrmPrescriptionsScreen extends ConsumerStatefulWidget {
  const CrmPrescriptionsScreen({super.key});

  @override
  ConsumerState<CrmPrescriptionsScreen> createState() =>
      _CrmPrescriptionsScreenState();
}

class _CrmPrescriptionsScreenState
    extends ConsumerState<CrmPrescriptionsScreen> {
  final List<String> _diagnoses = ['Viral Fever', 'Acute Pharyngitis'];
  final List<CrmMedicine> _medicines = [
    CrmMedicine(name: 'Paracetamol 650 mg', dose: '1 Tab', frequency: 'TDS', duration: '5 Days', instruction: 'After food'),
    CrmMedicine(name: 'Azithromycin 500 mg', dose: '1 Tab', frequency: 'OD', duration: '3 Days', instruction: 'After food'),
    CrmMedicine(name: 'Cetirizine 10 mg', dose: '1 Tab', frequency: 'HS', duration: '5 Days', instruction: 'At night'),
    CrmMedicine(name: 'Domperidone 10 mg', dose: '1 Tab', frequency: 'TDS', duration: '5 Days', instruction: 'Before food'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Prescription Generation', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            const Text('Create digital prescriptions with diagnosis and dosage instructions', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
            const SizedBox(height: 20),
            CrmDiagnosisSection(
              diagnoses: _diagnoses,
              onAddDiagnosis: (d) => setState(() => _diagnoses.add(d)),
              onRemoveDiagnosis: (i) => setState(() => _diagnoses.removeAt(i)),
            ),
            const SizedBox(height: 20),
            CrmMedicinesTable(
              medicines: _medicines,
              onAddMedicine: () => showCrmAddMedicineDialog(
                context,
                onAdded: (m) => setState(() => _medicines.add(m)),
              ),
              onRemoveMedicine: (i) => setState(() => _medicines.removeAt(i)),
            ),
          ],
        ),
      ),
    );
  }
}
