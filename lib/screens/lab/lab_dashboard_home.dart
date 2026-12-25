import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/lab_models.dart';
import '../../../services/lab_data_service.dart';
import '../../../utils/responsive.dart';
import '../../../utils/server_time_helper.dart';
import 'widgets/lab_home_widgets.dart';
import 'widgets/new_booking_modal.dart';

class LabDashboardHome extends StatefulWidget {
  const LabDashboardHome({super.key});

  @override
  State<LabDashboardHome> createState() => _LabDashboardHomeState();
}

class _LabDashboardHomeState extends State<LabDashboardHome> {
  DateTimeRange? _selectedDateRange;
  List<LabBooking> _bookings = [];
  List<LabReport> _reports = [];
  List<LabActivity> _activities = [];

  @override
  void initState() {
    super.initState();
    final now = ServerTimeHelper.nowIst();
    _selectedDateRange = DateTimeRange(start: now.subtract(const Duration(days: 7)), end: now);
    _loadData();
  }

  Future<void> _loadData() async {
    final results = await Future.wait([
      LabDataService.getBookings(),
      LabDataService.getReports(),
      LabDataService.getActivities(),
    ]);
    if (!mounted) return;
    setState(() {
      _bookings = results[0] as List<LabBooking>;
      _reports = results[1] as List<LabReport>;
      _activities = results[2] as List<LabActivity>;
    });
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDateRange) {
      setState(() => _selectedDateRange = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fmt = DateFormat('dd MMM yyyy');
    final rangeText = _selectedDateRange == null
        ? 'Select Date Range'
        : '${fmt.format(_selectedDateRange!.start)} - ${fmt.format(_selectedDateRange!.end)}';

    final rangeStart = _selectedDateRange == null
        ? null
        : DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day);
    final rangeEnd = _selectedDateRange == null
        ? null
        : DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day, 23, 59, 59);

    final rangeBookings = rangeStart == null || rangeEnd == null
        ? _bookings
        : _bookings.where((b) => !b.bookingDate.isBefore(rangeStart) && !b.bookingDate.isAfter(rangeEnd)).toList();
    final rangeReports = rangeStart == null || rangeEnd == null
        ? _reports
        : _reports.where((r) => !r.reportDate.isBefore(rangeStart) && !r.reportDate.isAfter(rangeEnd)).toList();

    final collected = rangeBookings.where((b) => b.status == 'Sample Collected').length;
    final pending = rangeBookings.where((b) => b.status == 'Pending').length;
    final ready = rangeBookings.where((b) => b.status == 'Ready').length;
    final delivered = rangeBookings.where((b) => b.status == 'Delivered').length;

    final statCards = [
      LabStatCard(title: 'Total Bookings', value: '${rangeBookings.length}', trend: 'Live count', icon: Icons.people_alt, bgColor: const Color(0xFFFFF7ED), iconColor: const Color(0xFFEA580C)),
      LabStatCard(title: 'Samples Collected', value: '$collected', trend: 'In lab', icon: Icons.science, bgColor: const Color(0xFFEFF6FF), iconColor: const Color(0xFF2563EB)),
      LabStatCard(title: 'Reports Generated', value: '${rangeReports.length}', trend: 'Total reports', icon: Icons.description, bgColor: const Color(0xFFF3E8FF), iconColor: const Color(0xFF9333EA)),
      LabStatCard(title: 'Reports Delivered', value: '$delivered', trend: 'Completed', icon: Icons.check_circle, bgColor: const Color(0xFFDCFCE7), iconColor: const Color(0xFF16A34A)),
    ];

    final quickActions = [
      LabQuickActionTile(
        title: 'New Booking',
        icon: Icons.calendar_today,
        color: const Color(0xFFEA580C),
        onTap: () => showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: NewBookingModal(onBookingCreated: _loadData),
          ),
        ),
      ),
      LabQuickActionTile(title: 'Add Test', icon: Icons.science, color: const Color(0xFFEA580C), onTap: () => context.go('/lab/tests')),
      LabQuickActionTile(title: 'Upload Report', icon: Icons.upload_file, color: const Color(0xFFEA580C), onTap: () => context.go('/lab/reports')),
      LabQuickActionTile(title: 'Invoice', icon: Icons.receipt_long, color: const Color(0xFFEA580C), onTap: () => context.go('/lab/accounts')),
    ];

    final leftCol = Column(
      children: [
        LabCardWrapper(title: 'Booking & Report Trend', action: 'Selected Range', height: 280, child: LabTrendChart(bookingsCount: rangeBookings.length, reportsCount: rangeReports.length)),
        const SizedBox(height: 20),
        LabCardWrapper(title: 'Recent Bookings', action: 'View All', onActionTap: () => context.go('/lab/bookings'), height: 280, child: LabRecentBookingsList(bookings: _bookings)),
      ],
    );
    final rightCol = Column(
      children: [
        LabCardWrapper(title: 'Test Status', height: 260, child: LabStatusDonutChart(pending: pending, collected: collected, ready: ready, delivered: delivered)),
        const SizedBox(height: 20),
        LabCardWrapper(title: 'Recent Activities', action: 'View All', onActionTap: () => context.go('/lab/history'), height: 300, child: LabRecentActivitiesList(activities: _activities)),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 28 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 12,
            spacing: 16,
            children: [
              Text('Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B))),
              InkWell(
                onTap: _pickDateRange,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.calendar_today, size: 15, color: Color(0xFFEA580C)), const SizedBox(width: 8), Text(rangeText, style: TextStyle(fontSize: 13, color: isDark ? Colors.white : const Color(0xFF1E293B)))]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          isDesktop
              ? Row(children: statCards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: c))).toList())
              : Column(children: statCards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: c)).toList()),
          const SizedBox(height: 20),
          isDesktop
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 2, child: leftCol), const SizedBox(width: 20), Expanded(flex: 1, child: rightCol)])
              : Column(children: [leftCol, const SizedBox(height: 20), rightCol]),
          const SizedBox(height: 20),
          Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          const SizedBox(height: 12),
          isDesktop
              ? Row(children: quickActions.map((q) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: q))).toList())
              : Column(children: quickActions.map((q) => Padding(padding: const EdgeInsets.only(bottom: 12), child: q)).toList()),
        ],
      ),
    );
  }
}
