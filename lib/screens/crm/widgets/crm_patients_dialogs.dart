import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../models/crm_models.dart';
import '../../../services/crm_data_service.dart';

// --- CRM Patients Dialogs ---
class CrmPatientsDialogs {
  static void showAddOrEditPatientDialog(
    BuildContext context, {
    CrmPatient? existing,
    required VoidCallback onSaved,
  }) {
    final nameCtrl = TextEditingController(text: existing?.name);
    final phoneCtrl = TextEditingController(text: existing?.phone);
    final ageCtrl = TextEditingController(text: existing?.age.toString() ?? '');
    final emailCtrl = TextEditingController(text: existing?.email);
    final addressCtrl = TextEditingController(text: existing?.address);
    String gender = existing?.gender ?? 'Male';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Patient' : 'Edit Patient'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name', isDense: true, border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: phoneCtrl,
                          decoration: const InputDecoration(labelText: 'Phone', isDense: true, border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Age', isDense: true, border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: gender,
                    decoration: const InputDecoration(labelText: 'Gender', isDense: true, border: OutlineInputBorder()),
                    items: const ['Male', 'Female', 'Other']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => gender = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email', isDense: true, border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Address', isDense: true, border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final patient = CrmPatient(
                  id: existing?.id ?? const Uuid().v4(),
                  uhid: existing?.uhid ?? 'UHID-${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  age: int.tryParse(ageCtrl.text.trim()) ?? 0,
                  gender: gender,
                  email: emailCtrl.text.trim(),
                  address: addressCtrl.text.trim(),
                  bloodGroup: existing?.bloodGroup ?? 'O+',
                  status: existing?.status ?? 'Active',
                  lastVisit: existing?.lastVisit ?? DateTime.now(),
                );
                if (existing == null) {
                  await CrmDataService.addPatient(patient);
                } else {
                  await CrmDataService.updatePatient(patient);
                }
                if (ctx.mounted) Navigator.pop(ctx);
                onSaved();
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white),
              child: Text(existing == null ? 'Add Patient' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  static void showAddNoteDialog(
    BuildContext context, {
    required String patientId,
    required ValueChanged<CrmNote> onSaved,
  }) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Clinical Note'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Note', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              final note = CrmNote(
                id: const Uuid().v4(),
                patientId: patientId,
                note: ctrl.text.trim(),
                author: 'CRM Admin',
                createdAt: DateTime.now(),
              );
              Navigator.pop(ctx);
              onSaved(note);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white),
            child: const Text('Save Note'),
          ),
        ],
      ),
    );
  }
}
