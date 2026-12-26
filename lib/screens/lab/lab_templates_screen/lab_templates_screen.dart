import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../models/lab_models.dart';
import '../../../../services/lab_data_service.dart';
import 'widget/lab_templates_dialogs.dart';
import 'widget/lab_templates_list.dart';

class LabTemplatesScreen extends StatefulWidget {
  const LabTemplatesScreen({super.key});

  @override
  State<LabTemplatesScreen> createState() => _LabTemplatesScreenState();
}

class _LabTemplatesScreenState extends State<LabTemplatesScreen> {
  List<LabTemplate> _templates = [];
  bool _isLoading = true;
  String _searchQuery = '';
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  LabTemplate? _selectedTemplate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final templates = await LabDataService.getTemplates();
    if (!mounted) return;
    setState(() {
      _templates = templates;
      if (_templates.isNotEmpty && _selectedTemplate == null) {
        _selectedTemplate = _templates.first;
      }
      _isLoading = false;
    });
  }

  Future<void> _navigateToCreateTemplate({LabTemplate? existingTemplate}) async {
    await context.push('/lab/templates/create', extra: existingTemplate);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _templates
        .where((t) => t.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
    final totalPages = (filtered.length / _itemsPerPage).ceil().clamp(1, 999);
    final safePage = _currentPage.clamp(1, totalPages);
    final pageItems =
        filtered.skip((safePage - 1) * _itemsPerPage).take(_itemsPerPage).toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lab Report Templates',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Create and manage diagnostic report templates',
            style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                height: 40,
                child: TextField(
                  onChanged: (v) => setState(() {
                    _searchQuery = v;
                    _currentPage = 1;
                  }),
                  decoration: InputDecoration(
                    hintText: 'Search templates...',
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
              ElevatedButton.icon(
                onPressed: () => _navigateToCreateTemplate(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Create Template'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEA580C),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LabTemplatesList(
            templates: pageItems,
            selectedTemplate: _selectedTemplate,
            currentPage: safePage,
            totalPages: totalPages,
            onPageChanged: (p) => setState(() => _currentPage = p),
            onSelectTemplate: (t) => setState(() => _selectedTemplate = t),
            onEditTemplate: (t) => _navigateToCreateTemplate(existingTemplate: t),
            onPreviewTemplate: (t) => LabTemplatesDialogs.showTemplatePreview(context, t),
            onDeleteTemplate: (t) async {
              await LabDataService.deleteTemplate(t.id);
              _loadData();
            },
          ),
        ],
      ),
    );
  }
}
