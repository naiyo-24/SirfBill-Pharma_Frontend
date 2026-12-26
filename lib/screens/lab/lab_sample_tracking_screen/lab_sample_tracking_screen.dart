import 'package:flutter/material.dart';
import '../../../../models/lab_models.dart';
import '../../../../services/lab_data_service.dart';
import 'widget/lab_sample_tracking_widgets.dart';

class LabSampleTrackingScreen extends StatefulWidget {
  const LabSampleTrackingScreen({super.key});

  @override
  State<LabSampleTrackingScreen> createState() =>
      _LabSampleTrackingScreenState();
}

class _LabSampleTrackingScreenState extends State<LabSampleTrackingScreen> {
  List<LabBooking> _bookings = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedTab = 'All Samples';
  LabBooking? _selectedBooking;

  static const _tabs = [
    'All Samples',
    'Pending',
    'Sample Collected',
    'Processing',
    'Ready',
    'Delivered',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final bookings = await LabDataService.getBookings();
    if (!mounted) return;
    setState(() {
      _bookings = bookings;
      if (_bookings.isNotEmpty && _selectedBooking == null) {
        _selectedBooking = _bookings.first;
      }
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _bookings.where((b) {
      final matchesTab = _selectedTab == 'All Samples' || b.status == _selectedTab;
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          b.patientName.toLowerCase().contains(q) ||
          b.id.toLowerCase().contains(q);
      return matchesTab && matchesSearch;
    }).toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sample Tracking',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Track sample collection, processing, and report readiness',
            style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tabs.map((tab) {
              final selected = _selectedTab == tab;
              return ChoiceChip(
                label: Text(tab),
                selected: selected,
                selectedColor: const Color(0xFF0284C7),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _selectedTab = tab),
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
                hintText: 'Search by patient or sample ID...',
                hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF94A3B8)),
                filled: true,
                fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          LabSampleTrackingTable(
            bookings: filtered,
            selectedBooking: _selectedBooking,
            onSelectBooking: (b) => setState(() => _selectedBooking = b),
            onStatusChanged: (b, newStatus) async {
              final updated = LabBooking(
                id: b.id,
                patientName: b.patientName,
                patientAge: b.patientAge,
                patientGender: b.patientGender,
                patientPhone: b.patientPhone,
                testIds: b.testIds,
                packageIds: b.packageIds,
                totalAmount: b.totalAmount,
                bookingDate: b.bookingDate,
                status: newStatus,
              );
              await LabDataService.saveBooking(updated);
              _loadData();
            },
          ),
        ],
      ),
    );
  }
}
