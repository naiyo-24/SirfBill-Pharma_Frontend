import 'package:flutter/material.dart';
import '../../../../models/lab_models.dart';
import '../../../../services/lab_data_service.dart';
import '../../../../utils/responsive.dart';
import 'widget/lab_history_widgets.dart';

class LabHistoryScreen extends StatefulWidget {
  const LabHistoryScreen({super.key});

  @override
  State<LabHistoryScreen> createState() => _LabHistoryScreenState();
}

class _LabHistoryScreenState extends State<LabHistoryScreen> {
  List<LabActivity> _activities = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedTab = 'All Activities';
  LabActivity? _selectedActivity;

  static const _tabs = [
    'All Activities',
    'Booking',
    'Sample',
    'Report',
    'Communication',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final activities = await LabDataService.getActivities();
    if (!mounted) return;
    setState(() {
      _activities = activities;
      if (_activities.isNotEmpty) {
        _selectedActivity = _activities.first;
      }
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = Responsive.isDesktop(context);
    final filtered = _activities.where((a) {
      final matchesTab = _selectedTab == 'All Activities' || a.type == _selectedTab;
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          a.description.toLowerCase().contains(q) ||
          a.referenceId.toLowerCase().contains(q) ||
          (a.patientName?.toLowerCase().contains(q) ?? false);
      return matchesTab && matchesSearch;
    }).toList();

    final listWidget = LabHistoryList(
      activities: filtered,
      selectedActivity: _selectedActivity,
      onSelectActivity: (a) => setState(() => _selectedActivity = a),
    );
    final detailWidget = LabHistoryDetailCard(activity: _selectedActivity);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lab History & Audit Logs',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Track all laboratory bookings, samples, reports, and communications',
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
                selectedColor: const Color(0xFFEA580C),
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
                hintText: 'Search activity logs...',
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
