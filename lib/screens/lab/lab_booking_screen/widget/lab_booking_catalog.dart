import 'package:flutter/material.dart';
import '../../../../models/lab_models.dart';

class LabBookingCatalogItem {
  final String id;
  final String name;
  final String subtitle;
  final String category;
  final String sampleType;
  final double price;
  final double gstPercent;
  final bool isPackage;

  const LabBookingCatalogItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
    required this.sampleType,
    required this.price,
    this.gstPercent = 0.0,
    required this.isPackage,
  });
}

class LabBookingCatalog extends StatefulWidget {
  final List<LabTest> tests;
  final List<LabPackage> packages;
  final Set<String> selectedIds;
  final ValueChanged<LabBookingCatalogItem> onToggleItem;
  final bool isDark;

  const LabBookingCatalog({
    super.key,
    required this.tests,
    required this.packages,
    required this.selectedIds,
    required this.onToggleItem,
    required this.isDark,
  });

  @override
  State<LabBookingCatalog> createState() => _LabBookingCatalogState();
}

class _LabBookingCatalogState extends State<LabBookingCatalog> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LabBookingCatalogItem> get _allItems {
    final activeTests = widget.tests.where((t) => t.isActive).map(
          (t) => LabBookingCatalogItem(
            id: 'test_${t.id}',
            name: t.name,
            subtitle: t.testCode.isNotEmpty ? 'Code: ${t.testCode}' : t.reportingTime,
            category: t.category,
            sampleType: t.sampleType,
            price: t.price,
            isPackage: false,
          ),
        );
    final activePackages = widget.packages.where((p) => p.isActive).map(
          (p) => LabBookingCatalogItem(
            id: 'pkg_${p.id}',
            name: p.name,
            subtitle: '${p.testIds.length} tests included',
            category: p.category,
            sampleType: 'Package',
            price: p.discountedPrice,
            isPackage: true,
          ),
        );
    return [...activeTests, ...activePackages];
  }

  List<LabBookingCatalogItem> get _filteredItems {
    final q = _searchQuery.trim().toLowerCase();
    return _allItems.where((item) {
      if (_selectedFilter == 'Tests' && item.isPackage) return false;
      if (_selectedFilter == 'Packages' && !item.isPackage) return false;
      if (_selectedFilter != 'All' &&
          _selectedFilter != 'Tests' &&
          _selectedFilter != 'Packages' &&
          item.category != _selectedFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.sampleType.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = widget.isDark ? const Color(0xFF1E293B) : Colors.white;
    final border = widget.isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = widget.isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = widget.isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accent = Color(0xFF0284C7);

    final categories = <String>{
      'All',
      'Tests',
      'Packages',
      ..._allItems.map((e) => e.category).where((c) => c.isNotEmpty),
    }.toList();

    final items = _filteredItems;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: TextStyle(color: textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search lab test, package, or code...',
                    hintStyle: TextStyle(color: textMuted, fontSize: 13),
                    prefixIcon: Icon(Icons.search, color: textMuted, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close, color: textMuted, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: border),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Lab Tests & Packages',
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${items.length} items',
                      style: const TextStyle(
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: categories.map((cat) {
                        final selected = _selectedFilter == cat;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text(cat),
                            selected: selected,
                            onSelected: (_) => setState(() => _selectedFilter = cat),
                            selectedColor: accent,
                            backgroundColor: widget.isDark
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFF1F5F9),
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : textPrimary,
                              fontSize: 12,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                            ),
                            side: BorderSide(color: selected ? accent : border),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: widget.isDark
                  ? const Color(0xFF0F172A)
                  : const Color(0xFFF8FAFC),
              border: Border.symmetric(horizontal: BorderSide(color: border)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text('Test / Package',
                      style: TextStyle(
                          color: textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Code',
                      style: TextStyle(
                          color: textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Sample',
                      style: TextStyle(
                          color: textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
                SizedBox(
                  width: 72,
                  child: Text('Price (₹)',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          color: textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 88),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'No matching lab tests or packages found.',
                      style: TextStyle(color: textMuted, fontSize: 14),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => Divider(height: 1, color: border),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isAdded = widget.selectedIds.contains(item.id);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Text(
                                item.name,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                item.subtitle,
                                style: TextStyle(color: textMuted, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    item.sampleType,
                                    style: const TextStyle(
                                        color: accent,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 72,
                              child: Text(
                                '₹${item.price.toStringAsFixed(0)}',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 76,
                              child: ElevatedButton(
                                onPressed: () => widget.onToggleItem(item),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      isAdded ? const Color(0xFF16A34A) : accent,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 8),
                                  minimumSize: const Size(76, 32),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                                child: Text(isAdded ? 'Added ✓' : '+ Add',
                                    style: const TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
