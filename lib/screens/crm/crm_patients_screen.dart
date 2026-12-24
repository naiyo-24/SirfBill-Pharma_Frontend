import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/crm_models.dart';
import '../../../providers/crm_providers.dart';
import '../../../services/crm_data_service.dart';
import '../../../utils/responsive.dart';
import 'widgets/crm_patients_dialogs.dart';
import 'widgets/crm_patients_list.dart';

class CrmPatientsScreen extends ConsumerStatefulWidget {
  const CrmPatientsScreen({super.key});

  @override
  ConsumerState<CrmPatientsScreen> createState() => _CrmPatientsScreenState();
}

class _CrmPatientsScreenState extends ConsumerState<CrmPatientsScreen> {
  CrmPatient? _selectedPatient;
  List<CrmNote> _patientNotes = [];
  String _searchQuery = '';
  String _selectedGender = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await ref.read(crmPatientsProvider.notifier).loadPatients();
  }

  Future<void> _loadNotes(String patientId) async {
    final notes = await CrmDataService.getNotesForPatient(patientId);
    if (!mounted) return;
    setState(() => _patientNotes = notes);
  }

  @override
  Widget build(BuildContext context) {
    final patientsAsync = ref.watch(crmPatientsProvider);
    if (patientsAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final patients = patientsAsync.value ?? [];
    if (_selectedPatient == null && patients.isNotEmpty) {
      _selectedPatient = patients.first;
      _loadNotes(patients.first.id);
    }

    final filtered = patients.where((p) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.phone.toLowerCase().contains(q);
      final matchesGender = _selectedGender == 'All' || p.gender == _selectedGender;
      return matchesSearch && matchesGender;
    }).toList();

    final isDesktop = Responsive.isDesktop(context);
    final listWidget = CrmPatientsTable(
      patients: filtered,
      selectedPatient: _selectedPatient,
      onSelectPatient: (p) {
        setState(() => _selectedPatient = p);
        _loadNotes(p.id);
      },
      onEditPatient: (p) => CrmPatientsDialogs.showAddOrEditPatientDialog(
        context,
        existing: p,
        onSaved: _loadData,
      ),
      onDeletePatient: (p) async {
        await CrmDataService.deletePatient(p.id);
        _loadData();
      },
    );
    final detailWidget = CrmPatientDetailCard(
      patient: _selectedPatient,
      notes: _patientNotes,
      onAddNote: () {
        if (_selectedPatient == null) return;
        CrmPatientsDialogs.showAddNoteDialog(
          context,
          patientId: _selectedPatient!.id,
          onSaved: (note) => setState(() => _patientNotes.insert(0, note)),
        );
      },
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Patient Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 4),
          const Text('Manage patient profiles, demographics, and clinical notes', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                height: 40,
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search patients...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              DropdownButton<String>(
                value: _selectedGender,
                items: const ['All', 'Male', 'Female', 'Other']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedGender = v);
                },
              ),
              ElevatedButton.icon(
                onPressed: () => CrmPatientsDialogs.showAddOrEditPatientDialog(context, onSaved: _loadData),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Patient'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: listWidget),
                const SizedBox(width: 24),
                Expanded(flex: 2, child: detailWidget),
              ],
            )
          else
            Column(children: [listWidget, const SizedBox(height: 20), detailWidget]),
        ],
      ),
    );
  }
}
