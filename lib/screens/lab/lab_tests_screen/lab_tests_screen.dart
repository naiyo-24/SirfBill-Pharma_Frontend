import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/lab_providers.dart';
import 'widget/lab_tests_dialogs.dart';
import 'widget/lab_tests_filters.dart';
import 'widget/lab_tests_table.dart';

class LabTestsScreen extends ConsumerStatefulWidget {
  const LabTestsScreen({super.key});

  @override
  ConsumerState<LabTestsScreen> createState() => _LabTestsScreenState();
}

class _LabTestsScreenState extends ConsumerState<LabTestsScreen> {
  String _searchQuery = '';
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  String? _selectedStatus;
  String? _selectedTemplate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await ref.read(labTestsProvider.notifier).loadTests();
    await ref.read(labTemplatesProvider.notifier).loadTemplates();
    await ref.read(labCustomCategoriesProvider.notifier).loadCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final testsAsync = ref.watch(labTestsProvider);
    final templatesAsync = ref.watch(labTemplatesProvider);
    final customCategoriesAsync = ref.watch(labCustomCategoriesProvider);

    if (testsAsync.isLoading ||
        templatesAsync.isLoading ||
        customCategoriesAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final tests = testsAsync.value ?? [];
    final templates = templatesAsync.value ?? [];
    final customCategories = customCategoriesAsync.value ?? [];
    final categories = {
      ...tests.map((t) => t.category).where((c) => c.isNotEmpty),
      ...customCategories,
    }.toList()
      ..sort();

    final filteredTests = tests.where((t) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = t.name.toLowerCase().contains(q) ||
          t.testCode.toLowerCase().contains(q);
      final matchesCategory =
          _selectedCategory == null || t.category == _selectedCategory;
      final matchesStatus = _selectedStatus == null ||
          (_selectedStatus == 'Active' && t.isActive) ||
          (_selectedStatus == 'Inactive' && !t.isActive);
      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();

    final totalPages = (filteredTests.length / _itemsPerPage).ceil().clamp(1, 999);
    final safePage = _currentPage.clamp(1, totalPages);
    final start = (safePage - 1) * _itemsPerPage;
    final pageTests = filteredTests.skip(start).take(_itemsPerPage).toList();
    final activeCount = tests.where((t) => t.isActive).length;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lab Tests Catalog',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Manage diagnostic tests, pricing, and templates',
            style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: 240,
                child: LabTestStatCard(
                  title: 'Total Tests',
                  value: '${tests.length}',
                  subtitle: '$activeCount active',
                  icon: Icons.science_outlined,
                  bgColor: const Color(0xFFFFF7ED),
                  iconColor: const Color(0xFFEA580C),
                ),
              ),
              SizedBox(
                width: 240,
                child: LabTestStatCard(
                  title: 'Categories',
                  value: '${categories.length}',
                  subtitle: 'Diagnostic groups',
                  icon: Icons.category_outlined,
                  bgColor: const Color(0xFFEFF6FF),
                  iconColor: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LabTestsFilterBar(
            searchController: _searchController,
            onSearchChanged: (v) => setState(() {
              _searchQuery = v;
              _currentPage = 1;
            }),
            categories: categories,
            selectedCategory: _selectedCategory,
            onCategoryChanged: (v) => setState(() {
              _selectedCategory = v;
              _currentPage = 1;
            }),
            selectedStatus: _selectedStatus,
            onStatusChanged: (v) => setState(() {
              _selectedStatus = v;
              _currentPage = 1;
            }),
            templateNames: templates.map((t) => t.name).toList(),
            selectedTemplate: _selectedTemplate,
            onTemplateChanged: (v) => setState(() {
              _selectedTemplate = v;
              _currentPage = 1;
            }),
            onAddTest: () => LabTestsDialogs.showAddOrEditTestDialog(
              context,
              ref,
              categories: categories,
              templates: templates,
              onSaved: _loadData,
            ),
            onManageCategories: () => LabTestsDialogs.showCategoriesDialog(
              context,
              ref,
              categories: categories,
              onUpdated: _loadData,
            ),
            onExport: () => LabTestsDialogs.showExportDialog(
              context,
              tests: filteredTests,
            ),
          ),
          const SizedBox(height: 20),
          LabTestsTable(
            tests: pageTests,
            currentPage: safePage,
            totalPages: totalPages,
            onPageChanged: (p) => setState(() => _currentPage = p),
            onSelectTest: (t) => LabTestsDialogs.showAddOrEditTestDialog(
              context,
              ref,
              existingTest: t,
              categories: categories,
              templates: templates,
              onSaved: _loadData,
            ),
            onEditTest: (t) => LabTestsDialogs.showAddOrEditTestDialog(
              context,
              ref,
              existingTest: t,
              categories: categories,
              templates: templates,
              onSaved: _loadData,
            ),
            onDeleteTest: (t) async {
              await ref.read(labTestsProvider.notifier).deleteTest(t.id);
              _loadData();
            },
          ),
        ],
      ),
    );
  }
}
