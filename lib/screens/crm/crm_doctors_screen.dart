import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/crm_providers.dart';
import 'widgets/crm_doctors_widgets.dart';

class CrmDoctorsScreen extends ConsumerStatefulWidget {
  const CrmDoctorsScreen({super.key});

  @override
  ConsumerState<CrmDoctorsScreen> createState() => _CrmDoctorsScreenState();
}

class _CrmDoctorsScreenState extends ConsumerState<CrmDoctorsScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await ref.read(crmDoctorsProvider.notifier).loadDoctors();
  }

  @override
  Widget build(BuildContext context) {
    final doctorsAsync = ref.watch(crmDoctorsProvider);
    if (doctorsAsync.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
      );
    }

    final doctors = (doctorsAsync.value ?? []).where((d) {
      final q = _searchQuery.toLowerCase();
      return q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.specialization.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Doctor Inventory', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            const Text('Manage clinic doctors, specialties, and consultation fees', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
            const SizedBox(height: 20),
            SizedBox(
              width: 300,
              height: 40,
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search doctors by name or specialty...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            CrmDoctorsTable(doctors: doctors),
          ],
        ),
      ),
    );
  }
}
