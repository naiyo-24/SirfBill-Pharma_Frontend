import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/lab_models.dart';

// --- Lab Home Stat Card ---
class LabStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String trend;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;

  const LabStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.trend,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                const SizedBox(height: 2),
                Text(title, style: TextStyle(fontSize: 13, color: isDark ? Colors.grey[400] : const Color(0xFF64748B))),
                const SizedBox(height: 4),
                Text(trend, style: const TextStyle(fontSize: 11, color: Color(0xFF22C55E), fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Lab Home Card Wrapper ---
class LabCardWrapper extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onActionTap;
  final double height;
  final Widget child;

  const LabCardWrapper({
    super.key,
    required this.title,
    this.action,
    this.onActionTap,
    required this.height,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: height,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: const Color(0xFFEA580C), borderRadius: BorderRadius.circular(6)),
                    child: const Icon(Icons.analytics, size: 14, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                ],
              ),
              if (action != null)
                InkWell(
                  onTap: onActionTap,
                  child: Text(action!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFEA580C))),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// --- Lab Trend Line Chart ---
class LabTrendChart extends StatelessWidget {
  final int bookingsCount;
  final int reportsCount;

  const LabTrendChart({super.key, required this.bookingsCount, required this.reportsCount});

  @override
  Widget build(BuildContext context) {
    final b = bookingsCount.toDouble().clamp(1.0, 500.0);
    final r = reportsCount.toDouble().clamp(1.0, 500.0);
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [FlSpot(0, b * 0.4), FlSpot(1, b * 0.6), FlSpot(2, b * 0.5), FlSpot(3, b * 0.8), FlSpot(4, b)],
            isCurved: true,
            color: const Color(0xFFEA580C),
            barWidth: 3,
          ),
          LineChartBarData(
            spots: [FlSpot(0, r * 0.3), FlSpot(1, r * 0.5), FlSpot(2, r * 0.45), FlSpot(3, r * 0.7), FlSpot(4, r)],
            isCurved: true,
            color: const Color(0xFF2563EB),
            barWidth: 3,
          ),
        ],
      ),
    );
  }
}

// --- Lab Status Donut Chart ---
class LabStatusDonutChart extends StatelessWidget {
  final int pending;
  final int collected;
  final int ready;
  final int delivered;

  const LabStatusDonutChart({
    super.key,
    required this.pending,
    required this.collected,
    required this.ready,
    required this.delivered,
  });

  @override
  Widget build(BuildContext context) {
    final total = pending + collected + ready + delivered;
    if (total == 0) {
      return const Center(child: Text('No test data yet', style: TextStyle(color: Colors.grey)));
    }
    return PieChart(
      PieChartData(
        centerSpaceRadius: 36,
        sectionsSpace: 2,
        sections: [
          PieChartSectionData(value: pending.toDouble(), color: Colors.orange, title: '$pending', radius: 28, titleStyle: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
          PieChartSectionData(value: collected.toDouble(), color: Colors.blue, title: '$collected', radius: 28, titleStyle: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
          PieChartSectionData(value: ready.toDouble(), color: Colors.green, title: '$ready', radius: 28, titleStyle: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
          PieChartSectionData(value: delivered.toDouble(), color: Colors.teal, title: '$delivered', radius: 28, titleStyle: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// --- Recent Bookings & Activities Lists ---
class LabRecentBookingsList extends StatelessWidget {
  final List<LabBooking> bookings;
  const LabRecentBookingsList({super.key, required this.bookings});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) return const Center(child: Text('No recent bookings', style: TextStyle(color: Colors.grey)));
    return ListView.separated(
      itemCount: bookings.take(4).length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final b = bookings[i];
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(b.patientName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          subtitle: Text(DateFormat('dd MMM yyyy').format(b.bookingDate), style: const TextStyle(fontSize: 11)),
          trailing: Text(b.status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFEA580C))),
        );
      },
    );
  }
}

class LabRecentActivitiesList extends StatelessWidget {
  final List<LabActivity> activities;
  const LabRecentActivitiesList({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) return const Center(child: Text('No recent activities', style: TextStyle(color: Colors.grey)));
    return ListView.separated(
      itemCount: activities.take(5).length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final a = activities[i];
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(a.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          subtitle: Text(DateFormat('dd MMM, hh:mm a').format(a.dateTime), style: const TextStyle(fontSize: 11)),
        );
      },
    );
  }
}

// --- Lab Quick Action Tile ---
class LabQuickActionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const LabQuickActionTile({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
