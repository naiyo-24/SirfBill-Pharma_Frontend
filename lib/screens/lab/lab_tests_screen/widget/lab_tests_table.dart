import 'package:flutter/material.dart';
import '../../../../models/lab_models.dart';

// --- Lab Tests Table & Pagination ---
class LabTestsTable extends StatelessWidget {
  final List<LabTest> tests;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<LabTest> onSelectTest;
  final ValueChanged<LabTest> onEditTest;
  final ValueChanged<LabTest> onDeleteTest;

  const LabTestsTable({
    super.key,
    required this.tests,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    required this.onSelectTest,
    required this.onEditTest,
    required this.onDeleteTest,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: tests.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'No lab tests found',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              ),
            )
          : Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: 960,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            border: Border(
                              bottom: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Expanded(flex: 3, child: Text('TEST NAME', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                              Expanded(flex: 2, child: Text('CODE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                              Expanded(flex: 2, child: Text('CATEGORY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                              Expanded(flex: 2, child: Text('SAMPLE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                              Expanded(flex: 1, child: Text('PRICE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                              Expanded(flex: 1, child: Text('STATUS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                              SizedBox(width: 80, child: Text('ACTIONS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                            ],
                          ),
                        ),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: tests.length,
                          separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
                          itemBuilder: (context, index) {
                            final test = tests[index];
                            return InkWell(
                              onTap: () => onSelectTest(test),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        test.name,
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E293B)),
                                      ),
                                    ),
                                    Expanded(flex: 2, child: Text(test.testCode, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)))),
                                    Expanded(flex: 2, child: Text(test.category, style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)))),
                                    Expanded(flex: 2, child: Text(test.sampleType, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)))),
                                    Expanded(flex: 1, child: Text('₹${test.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
                                    Expanded(
                                      flex: 1,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: (test.isActive ? Colors.green : Colors.grey).withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          test.isActive ? 'Active' : 'Inactive',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: test.isActive ? Colors.green[700] : Colors.grey[700],
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 80,
                                      child: Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF64748B)),
                                            onPressed: () => onEditTest(test),
                                            tooltip: 'Edit',
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                            onPressed: () => onDeleteTest(test),
                                            tooltip: 'Delete',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (totalPages > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Text('Page $currentPage of $totalPages', style: const TextStyle(fontSize: 13)),
                        IconButton(
                          onPressed: currentPage < totalPages ? () => onPageChanged(currentPage + 1) : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
