import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/crm_models.dart';
import '../../../providers/crm_providers.dart';
import '../../../utils/responsive.dart';
import 'widgets/crm_appointments_widgets.dart';

class CrmAppointmentsScreen extends ConsumerStatefulWidget {
  const CrmAppointmentsScreen({super.key});

  @override
  ConsumerState<CrmAppointmentsScreen> createState() =>
      _CrmAppointmentsScreenState();
}

class _CrmAppointmentsScreenState extends ConsumerState<CrmAppointmentsScreen> {
  CrmAppointment? _selectedAppointment;
  String _activeTab = 'All Appointments';
  String _searchQuery = '';

  static const _tabs = [
    'All Appointments',
    'Confirmed',
    'Pending',
    'Completed',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await ref.read(crmAppointmentsProvider.notifier).loadAppointments();
  }

  @override
  Widget build(BuildContext context) {
    final appointmentsAsync = ref.watch(crmAppointmentsProvider);
    if (appointmentsAsync.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF7C3AED))),
      );
    }

    final appointments = appointmentsAsync.value ?? [];
    if (appointments.isNotEmpty && _selectedAppointment == null) {
      _selectedAppointment = appointments.first;
    }

    final filtered = appointments.where((a) {
      final matchesTab = _activeTab == 'All Appointments' || a.status == _activeTab;
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          a.patientName.toLowerCase().contains(q) ||
          a.doctorName.toLowerCase().contains(q);
      return matchesTab && matchesSearch;
    }).toList();

    final isDesktop = Responsive.isDesktop(context);
    final listWidget = CrmAppointmentsList(
      appointments: filtered,
      selectedAppointment: _selectedAppointment,
      onSelectAppointment: (a) => setState(() => _selectedAppointment = a),
    );
    final detailWidget = CrmAppointmentDetailCard(appointment: _selectedAppointment);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Appointment Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            const Text('Schedule, track, and manage clinic appointments', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _tabs.map((tab) {
                final selected = _activeTab == tab;
                return ChoiceChip(
                  label: Text(tab),
                  selected: selected,
                  selectedColor: const Color(0xFF7C3AED),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _activeTab = tab),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 300,
              height: 40,
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search by patient or doctor...',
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
                  Expanded(flex: 2, child: detailWidget),
                ],
              )
            else
              Column(children: [listWidget, const SizedBox(height: 20), detailWidget]),
          ],
        ),
      ),
    );
  }
}
