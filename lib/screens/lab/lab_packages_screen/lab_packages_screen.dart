import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../models/lab_models.dart';
import '../../../../providers/lab_providers.dart';
import 'widget/lab_packages_dialogs.dart';
import 'widget/lab_packages_list.dart';

class LabPackagesScreen extends ConsumerStatefulWidget {
  const LabPackagesScreen({super.key});

  @override
  ConsumerState<LabPackagesScreen> createState() => _LabPackagesScreenState();
}

class _LabPackagesScreenState extends ConsumerState<LabPackagesScreen> {
  String _searchQuery = '';
  LabPackage? _selectedPackage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await ref.read(labPackagesProvider.notifier).loadPackages();
    await ref.read(labTestsProvider.notifier).loadTests();
  }

  @override
  Widget build(BuildContext context) {
    final packagesAsync = ref.watch(labPackagesProvider);
    final testsAsync = ref.watch(labTestsProvider);

    if (packagesAsync.isLoading || testsAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final packages = packagesAsync.value ?? [];
    final allTests = testsAsync.value ?? [];
    final filtered = packages
        .where((p) =>
            p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.category.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lab Packages',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Create and manage diagnostic test bundles',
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
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search packages...',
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
                onPressed: () => LabPackagesDialogs.showAddOrEditPackageDialog(
                  context,
                  ref,
                  allTests: allTests,
                  onSaved: _loadData,
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Create Package'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LabPackagesList(
            packages: filtered,
            selectedPackage: _selectedPackage,
            onSelectPackage: (p) => setState(() => _selectedPackage = p),
            onEditPackage: (p) => LabPackagesDialogs.showAddOrEditPackageDialog(
              context,
              ref,
              existingPackage: p,
              allTests: allTests,
              onSaved: _loadData,
            ),
            onDeletePackage: (p) async {
              await ref.read(labPackagesProvider.notifier).deletePackage(p.id);
              _loadData();
            },
          ),
        ],
      ),
    );
  }
}
