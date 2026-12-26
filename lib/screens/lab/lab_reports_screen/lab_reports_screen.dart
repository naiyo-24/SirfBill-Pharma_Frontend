import 'package:flutter/material.dart';
import '../../../../models/lab_models.dart';
import '../../../../services/lab_data_service.dart';
import '../../../../utils/responsive.dart';
import 'widget/lab_reports_list.dart';
import 'widget/lab_reports_viewer.dart';

class LabReportsScreen extends StatefulWidget {
  const LabReportsScreen({super.key});

  @override
  State<LabReportsScreen> createState() => _LabReportsScreenState();
}

class _LabReportsScreenState extends State<LabReportsScreen> {
  List<LabReport> _reports = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedTab = 'All Reports';
  LabReport? _selectedReport;

  static const _tabs = [
    'All Reports',
    'Pending',
    'In Processing',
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
    final reports = await LabDataService.getReports();
    if (!mounted) return;
    setState(() {
      _reports = reports;
      if (_reports.isNotEmpty && _selectedReport == null) {
        _selectedReport = _reports.first;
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
    final filtered = _reports.where((r) {
      final matchesTab = _selectedTab == 'All Reports' || r.status == _selectedTab;
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          r.patientName.toLowerCase().contains(q) ||
          r.id.toLowerCase().contains(q);
      return matchesTab && matchesSearch;
    }).toList();

    final listWidget = LabReportsList(
      reports: filtered,
      selectedReport: _selectedReport,
      onSelectReport: (r) => setState(() => _selectedReport = r),
    );
    final viewerWidget = LabReportsViewer(report: _selectedReport);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lab Reports',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 4),
          const Text(
            'View, verify, and manage diagnostic lab reports',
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
                hintText: 'Search reports by patient or ID...',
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
                Expanded(flex: 2, child: viewerWidget),
              ],
            )
          else
            Column(children: [listWidget, const SizedBox(height: 20), viewerWidget]),
        ],
      ),
    );
  }
}
