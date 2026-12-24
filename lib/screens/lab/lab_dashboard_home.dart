import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'widgets/lab_home_widgets.dart';

class LabDashboardHome extends StatefulWidget {
  const LabDashboardHome({super.key});

  @override
  State<LabDashboardHome> createState() => _LabDashboardHomeState();
}

class _LabDashboardHomeState extends State<LabDashboardHome> {
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 7)),
      end: DateTime.now(),
    );
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFEA580C),
            onPrimary: Colors.white,
            onSurface: Color(0xFF1E293B),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && picked != _selectedDateRange) {
      setState(() => _selectedDateRange = picked);
    }
  }

  String _formatDateRange() {
    if (_selectedDateRange == null) return 'Select Date Range';
    final formatter = DateFormat('dd MMM yyyy');
    return '${formatter.format(_selectedDateRange!.start)} - ${formatter.format(_selectedDateRange!.end)}';
  }

  @override
  Widget build(BuildContext context) {
    final statCards = [
      const LabStatCard(title: 'Total Bookings', value: '256', trend: '+12%', icon: Icons.people_alt, bgColor: Color(0xFFFFF7ED), iconColor: Color(0xFFEA580C)),
      const LabStatCard(title: 'Samples Collected', value: '198', trend: '+8%', icon: Icons.science, bgColor: Color(0xFFEFF6FF), iconColor: Color(0xFF2563EB)),
      const LabStatCard(title: 'Reports Generated', value: '176', trend: '+18%', icon: Icons.description, bgColor: Color(0xFFF3E8FF), iconColor: Color(0xFF9333EA)),
      const LabStatCard(title: 'Reports Delivered', value: '142', trend: '+20%', icon: Icons.check_circle, bgColor: Color(0xFFDCFCE7), iconColor: Color(0xFF16A34A)),
    ];
    final quickActions = [
      const LabQuickActionTile(title: 'New Booking', icon: Icons.calendar_today, color: Color(0xFFEA580C)),
      const LabQuickActionTile(title: 'Add Test', icon: Icons.science, color: Color(0xFFEA580C)),
      const LabQuickActionTile(title: 'Upload Report', icon: Icons.upload_file, color: Color(0xFFEA580C)),
      const LabQuickActionTile(title: 'Invoice', icon: Icons.receipt_long, color: Color(0xFFEA580C)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 16,
            spacing: 16,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFEA580C), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.dashboard_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      SizedBox(height: 4),
                      Text('Overview of your laboratory operations', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
              InkWell(
                onTap: _pickDateRange,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE2E8F0)), borderRadius: BorderRadius.circular(8), color: Colors.white),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: Color(0xFFEA580C)),
                      const SizedBox(width: 8),
                      Text(_formatDateRange(), style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B))),
                      const SizedBox(width: 8),
                      const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF64748B)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth > 800
                ? Row(children: statCards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: c))).toList())
                : Column(children: statCards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 16), child: c)).toList()),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              const leftCol = Column(
                children: [
                  LabCardWrapper(title: 'Booking & Report Trend', action: 'Last 7 Days', height: 300, child: Center(child: Text('Chart Placeholder', style: TextStyle(color: Colors.grey)))),
                  SizedBox(height: 24),
                  LabCardWrapper(title: 'Recent Bookings', action: 'View All', height: 300, child: Center(child: Text('Table Placeholder', style: TextStyle(color: Colors.grey)))),
                ],
              );
              const rightCol = Column(
                children: [
                  LabCardWrapper(title: 'Test Status', height: 250, child: Center(child: Text('Donut Chart Placeholder', style: TextStyle(color: Colors.grey)))),
                  SizedBox(height: 24),
                  LabCardWrapper(title: 'Recent Activities', action: 'View All', height: 350, child: Center(child: Text('Timeline Placeholder', style: TextStyle(color: Colors.grey)))),
                ],
              );
              return constraints.maxWidth > 800
                  ? const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 2, child: leftCol), SizedBox(width: 24), Expanded(flex: 1, child: rightCol)])
                  : const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [leftCol, SizedBox(height: 24), rightCol]);
            },
          ),
          const SizedBox(height: 24),
          const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth > 800
                ? Row(children: quickActions.map((q) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: q))).toList())
                : Column(children: quickActions.map((q) => Padding(padding: const EdgeInsets.only(bottom: 16), child: q)).toList()),
          ),
        ],
      ),
    );
  }
}
