import 'package:flutter/material.dart';
import '../../../models/crm_models.dart';

// --- CRM Diagnosis Chips Section ---
class CrmDiagnosisSection extends StatelessWidget {
  final List<String> diagnoses;
  final ValueChanged<String> onAddDiagnosis;
  final ValueChanged<int> onRemoveDiagnosis;

  const CrmDiagnosisSection({
    super.key,
    required this.diagnoses,
    required this.onAddDiagnosis,
    required this.onRemoveDiagnosis,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = TextEditingController();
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
          const Text('Diagnosis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              diagnoses.length,
              (i) => Chip(
                label: Text(diagnoses[i]),
                onDeleted: () => onRemoveDiagnosis(i),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  decoration: const InputDecoration(
                    hintText: 'Add diagnosis...',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  if (ctrl.text.trim().isEmpty) return;
                  onAddDiagnosis(ctrl.text.trim());
                  ctrl.clear();
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white),
                child: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- CRM Prescribed Medicines Table ---
class CrmMedicinesTable extends StatelessWidget {
  final List<CrmMedicine> medicines;
  final VoidCallback onAddMedicine;
  final ValueChanged<int> onRemoveMedicine;

  const CrmMedicinesTable({
    super.key,
    required this.medicines,
    required this.onAddMedicine,
    required this.onRemoveMedicine,
  });

  @override
  Widget build(BuildContext context) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Prescribed Medicines', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
              ElevatedButton.icon(
                onPressed: onAddMedicine,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Medicine'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: medicines.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final m = medicines[i];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                subtitle: Text('${m.dose} • ${m.frequency} • ${m.duration} (${m.instruction})', style: const TextStyle(fontSize: 12)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                  onPressed: () => onRemoveMedicine(i),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// --- Add Medicine Dialog ---
void showCrmAddMedicineDialog(
  BuildContext context, {
  required ValueChanged<CrmMedicine> onAdded,
}) {
  final nameCtrl = TextEditingController();
  final doseCtrl = TextEditingController(text: '1 Tab');
  final freqCtrl = TextEditingController(text: 'BD');
  final durCtrl = TextEditingController(text: '5 Days');
  final instCtrl = TextEditingController(text: 'After food');

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Add Medicine'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Medicine Name', isDense: true, border: OutlineInputBorder())),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: doseCtrl, decoration: const InputDecoration(labelText: 'Dose', isDense: true, border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: freqCtrl, decoration: const InputDecoration(labelText: 'Frequency', isDense: true, border: OutlineInputBorder()))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: durCtrl, decoration: const InputDecoration(labelText: 'Duration', isDense: true, border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: instCtrl, decoration: const InputDecoration(labelText: 'Instruction', isDense: true, border: OutlineInputBorder()))),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (nameCtrl.text.trim().isEmpty) return;
            onAdded(CrmMedicine(
              name: nameCtrl.text.trim(),
              dose: doseCtrl.text.trim(),
              frequency: freqCtrl.text.trim(),
              duration: durCtrl.text.trim(),
              instruction: instCtrl.text.trim(),
            ));
            Navigator.pop(ctx);
          },
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white),
          child: const Text('Add'),
        ),
      ],
    ),
  );
}
