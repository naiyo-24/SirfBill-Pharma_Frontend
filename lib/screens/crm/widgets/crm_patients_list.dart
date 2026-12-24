import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/crm_models.dart';

// --- CRM Patients Table ---
class CrmPatientsTable extends StatelessWidget {
  final List<CrmPatient> patients;
  final CrmPatient? selectedPatient;
  final ValueChanged<CrmPatient> onSelectPatient;
  final ValueChanged<CrmPatient> onEditPatient;
  final ValueChanged<CrmPatient> onDeletePatient;

  const CrmPatientsTable({
    super.key,
    required this.patients,
    required this.selectedPatient,
    required this.onSelectPatient,
    required this.onEditPatient,
    required this.onDeletePatient,
  });

  @override
  Widget build(BuildContext context) {
    if (patients.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('No patients found', style: TextStyle(color: Color(0xFF64748B))),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: patients.length,
        separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
        itemBuilder: (context, index) {
          final p = patients[index];
          final isSelected = selectedPatient?.id == p.id;
          return InkWell(
            onTap: () => onSelectPatient(p),
            child: Container(
              color: isSelected ? const Color(0xFFF3E8FF).withValues(alpha: 0.4) : null,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFFF3E8FF),
                    child: Text(
                      p.name.isNotEmpty ? p.name[0].toUpperCase() : 'P',
                      style: const TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text('${p.age} yrs • ${p.gender} • ${p.phone}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF64748B)),
                    onPressed: () => onEditPatient(p),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    onPressed: () => onDeletePatient(p),
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- CRM Patient Detail & Notes Card ---
class CrmPatientDetailCard extends StatelessWidget {
  final CrmPatient? patient;
  final List<CrmNote> notes;
  final VoidCallback onAddNote;

  const CrmPatientDetailCard({
    super.key,
    required this.patient,
    required this.notes,
    required this.onAddNote,
  });

  @override
  Widget build(BuildContext context) {
    if (patient == null) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('Select a patient to view details', style: TextStyle(color: Color(0xFF64748B))),
        ),
      );
    }

    final p = patient!;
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
          Text(p.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 4),
          Text('${p.age} yrs • ${p.gender} • ${p.phone}', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
          if (p.email.isNotEmpty) Text(p.email, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          if (p.address.isNotEmpty) Text(p.address, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Clinical Notes', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: onAddNote,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Note'),
              ),
            ],
          ),
          if (notes.isEmpty)
            const Text('No notes recorded', style: TextStyle(fontSize: 12, color: Colors.grey))
          else
            ...notes.map(
              (n) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(n.note, style: const TextStyle(fontSize: 13)),
                    Text(
                      DateFormat('dd MMM yyyy, hh:mm a').format(n.createdAt),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
