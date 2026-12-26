import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/lab_models.dart';

// --- Lab Report Viewer ---
class LabReportsViewer extends StatelessWidget {
  final LabReport? report;

  const LabReportsViewer({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (report == null) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('Select a report to view details', style: TextStyle(color: Color(0xFF64748B))),
        ),
      );
    }

    final r = report!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.patientName,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 4),
          Text(
            'Report ID: ${r.reportId} • ${DateFormat('dd MMM yyyy, hh:mm a').format(r.reportDate)} • ${r.status}',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const Divider(height: 24),
          Text(
            'Report Details',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 10),
          _infoRow('Tests / Package', r.testsPackageName),
          _infoRow('Sample ID', '${r.sampleId} (${r.sampleType})'),
          _infoRow('Referred By', r.referredBy),
          _infoRow('Phone', r.patientPhone),
          _infoRow('Age / Gender', '${r.patientAge} / ${r.patientGender}'),
          _infoRow('Delivery Status', r.isSent ? 'Sent' : 'Not Sent'),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
