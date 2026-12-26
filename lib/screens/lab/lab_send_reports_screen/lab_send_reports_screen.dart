import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../models/lab_models.dart';
import '../../../../services/lab_data_service.dart';
import 'widget/lab_send_reports_widgets.dart';

class LabSendReportsScreen extends StatefulWidget {
  const LabSendReportsScreen({super.key});

  @override
  State<LabSendReportsScreen> createState() => _LabSendReportsScreenState();
}

class _LabSendReportsScreenState extends State<LabSendReportsScreen> {
  List<LabReport> _reports = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedTab = 'All Reports';

  static const _tabs = ['All Reports', 'Ready', 'Pending', 'Sent'];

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
      _isLoading = false;
    });
  }

  Future<void> _sendWhatsApp(LabReport r) async {
    final phone = r.patientPhone.replaceAll(RegExp(r'[^0-9]'), '');
    final msg = Uri.encodeComponent(
      'Hello ${r.patientName}, your lab report (${r.reportId}) for ${r.testsPackageName} is ${r.status}.',
    );
    final uri = Uri.parse('https://wa.me/$phone?text=$msg');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _markSent(LabReport r) {
    setState(() {
      final idx = _reports.indexWhere((item) => item.id == r.id);
      if (idx != -1) {
        _reports[idx] = LabReport(
          id: r.id,
          reportId: r.reportId,
          patientName: r.patientName,
          patientPhone: r.patientPhone,
          patientAge: r.patientAge,
          patientGender: r.patientGender,
          referredBy: r.referredBy,
          testsPackageName: r.testsPackageName,
          reportDate: r.reportDate,
          status: 'Delivered',
          isSent: true,
          sampleId: r.sampleId,
          sampleType: r.sampleType,
          collectionDate: r.collectionDate,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _reports.where((r) {
      final matchesTab = _selectedTab == 'All Reports' ||
          (_selectedTab == 'Sent' ? r.isSent : r.status == _selectedTab);
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          r.patientName.toLowerCase().contains(q) ||
          r.reportId.toLowerCase().contains(q);
      return matchesTab && matchesSearch;
    }).toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Send Reports',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Deliver diagnostic reports to patients via WhatsApp',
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
                hintText: 'Search by patient or report ID...',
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
          LabSendReportsTable(
            reports: filtered,
            onSendWhatsApp: _sendWhatsApp,
            onMarkSent: _markSent,
          ),
        ],
      ),
    );
  }
}
