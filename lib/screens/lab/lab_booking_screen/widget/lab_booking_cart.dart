import 'package:flutter/material.dart';
import 'lab_booking_catalog.dart';

class LabBookingCart extends StatefulWidget {
  final List<LabBookingCatalogItem> items;
  final ValueChanged<String> onRemoveItem;
  final VoidCallback onClearCart;
  final void Function({
    required String patientName,
    required String phone,
    required String age,
    required String gender,
    required String doctor,
    required double netTotal,
    required double advancePaid,
    required double balanceDue,
    required String paymentMode,
  }) onConfirmBooking;
  final bool isDark;

  const LabBookingCart({
    super.key,
    required this.items,
    required this.onRemoveItem,
    required this.onClearCart,
    required this.onConfirmBooking,
    required this.isDark,
  });

  @override
  State<LabBookingCart> createState() => _LabBookingCartState();
}

class _LabBookingCartState extends State<LabBookingCart> {
  final _searchPatientCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _doctorCtrl = TextEditingController();
  final _discountCtrl = TextEditingController(text: '0');
  final _advanceCtrl = TextEditingController(text: '0');

  String _gender = 'Male';
  String _paymentMode = 'Cash';
  bool _isDiscountPercent = false;
  bool _excludeGst = false;

  @override
  void dispose() {
    _searchPatientCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _doctorCtrl.dispose();
    _discountCtrl.dispose();
    _advanceCtrl.dispose();
    super.dispose();
  }

  double get _subtotal => widget.items.fold(0.0, (sum, e) => sum + e.price);

  double get _discountAmount {
    final raw = double.tryParse(_discountCtrl.text) ?? 0.0;
    if (raw <= 0) return 0.0;
    final amt = _isDiscountPercent ? (_subtotal * raw / 100.0) : raw;
    return amt.clamp(0.0, _subtotal);
  }

  double get _gstAmount {
    if (_excludeGst) return 0.0;
    return widget.items.fold(0.0, (sum, e) {
      final itemShare = _subtotal > 0 ? (e.price / _subtotal) : 0.0;
      final taxable = (e.price - (_discountAmount * itemShare)).clamp(0.0, e.price);
      return sum + (taxable * e.gstPercent / 100.0);
    });
  }

  double get _netTotal => (_subtotal - _discountAmount + _gstAmount).clamp(0.0, double.infinity);

  double get _advancePaid {
    final raw = double.tryParse(_advanceCtrl.text) ?? 0.0;
    return raw.clamp(0.0, _netTotal);
  }

  double get _balanceDue => (_netTotal - _advancePaid).clamp(0.0, _netTotal);

  @override
  Widget build(BuildContext context) {
    final cardBg = widget.isDark ? const Color(0xFF1E293B) : Colors.white;
    final fieldBg = widget.isDark ? const Color(0xFF0F172A) : Colors.white;
    final border = widget.isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = widget.isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = widget.isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accent = Color(0xFF0284C7);

    InputDecoration dec(String label, {Widget? prefixIcon}) => InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: textMuted, fontSize: 12),
          prefixIcon: prefixIcon,
          filled: true,
          fillColor: fieldBg,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: border)),
        );

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Current Booking',
                  style: TextStyle(color: textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
                ),
                TextButton.icon(
                  onPressed: widget.items.isEmpty ? null : widget.onClearCart,
                  icon: const Icon(Icons.delete_outline, size: 16, color: Colors.redAccent),
                  label: const Text('Clear All', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: border),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Cart Table
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 22, child: Text('#', style: TextStyle(color: textMuted, fontSize: 11, fontWeight: FontWeight.w700))),
                        Expanded(flex: 4, child: Text('Item Name', style: TextStyle(color: textMuted, fontSize: 11, fontWeight: FontWeight.w700))),
                        SizedBox(width: 54, child: Text('Price (₹)', textAlign: TextAlign.right, style: TextStyle(color: textMuted, fontSize: 11, fontWeight: FontWeight.w700))),
                        SizedBox(width: 44, child: Text('GST %', textAlign: TextAlign.right, style: TextStyle(color: textMuted, fontSize: 11, fontWeight: FontWeight.w700))),
                        SizedBox(width: 56, child: Text('Total (₹)', textAlign: TextAlign.right, style: TextStyle(color: textMuted, fontSize: 11, fontWeight: FontWeight.w700))),
                        const SizedBox(width: 28),
                      ],
                    ),
                  ),
                  if (widget.items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Center(child: Text('Cart is empty', style: TextStyle(color: textMuted, fontSize: 13))),
                    )
                  else
                    ...widget.items.asMap().entries.map((entry) {
                      final i = entry.key + 1;
                      final item = entry.value;
                      final gst = _excludeGst ? 0.0 : item.gstPercent;
                      final lineTotal = item.price * (1 + gst / 100.0);
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        child: Row(
                          children: [
                            SizedBox(width: 22, child: Text('$i', style: TextStyle(color: textMuted, fontSize: 12))),
                            Expanded(flex: 4, child: Text(item.name, style: TextStyle(color: textPrimary, fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                            SizedBox(width: 54, child: Text(item.price.toStringAsFixed(0), textAlign: TextAlign.right, style: TextStyle(color: textPrimary, fontSize: 12))),
                            SizedBox(width: 44, child: Text('${gst.toStringAsFixed(0)}%', textAlign: TextAlign.right, style: TextStyle(color: textMuted, fontSize: 12))),
                            SizedBox(width: 56, child: Text(lineTotal.toStringAsFixed(0), textAlign: TextAlign.right, style: TextStyle(color: textPrimary, fontSize: 12, fontWeight: FontWeight.w600))),
                            SizedBox(
                              width: 28,
                              child: IconButton(
                                icon: const Icon(Icons.close, size: 15, color: Colors.redAccent),
                                onPressed: () => widget.onRemoveItem(item.id),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 12),

                  // 2. Tinted Patient Details Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: accent.withValues(alpha: 0.28)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 16, color: accent),
                            const SizedBox(width: 6),
                            Text('Patient Details', style: TextStyle(color: accent, fontSize: 13, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _searchPatientCtrl,
                          style: TextStyle(color: textPrimary, fontSize: 13),
                          decoration: dec('Search Patient (name or phone)...', prefixIcon: Icon(Icons.search, size: 16, color: textMuted)),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(child: TextField(controller: _nameCtrl, onChanged: (_) => setState(() {}), style: TextStyle(color: textPrimary, fontSize: 13), decoration: dec('Patient Name *'))),
                            const SizedBox(width: 8),
                            Expanded(child: TextField(controller: _phoneCtrl, onChanged: (_) => setState(() {}), keyboardType: TextInputType.phone, style: TextStyle(color: textPrimary, fontSize: 13), decoration: dec('Phone *'))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            SizedBox(width: 72, child: TextField(controller: _ageCtrl, keyboardType: TextInputType.number, style: TextStyle(color: textPrimary, fontSize: 13), decoration: dec('Age'))),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _gender,
                                dropdownColor: cardBg,
                                style: TextStyle(color: textPrimary, fontSize: 13),
                                decoration: dec('Gender'),
                                items: ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                                onChanged: (v) => setState(() => _gender = v ?? 'Male'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: TextField(controller: _doctorCtrl, style: TextStyle(color: textPrimary, fontSize: 13), decoration: dec('Doctor Name'))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. Booking Summary
                  Text('Booking Summary', style: TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _summaryRow('Total Items', '${widget.items.length}', textMuted, textPrimary),
                  _summaryRow('Subtotal', '₹${_subtotal.toStringAsFixed(2)}', textMuted, textPrimary),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _discountCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(color: textPrimary, fontSize: 13),
                          decoration: dec(_isDiscountPercent ? 'Discount (%)' : 'Discount (₹)'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ToggleButtons(
                        isSelected: [!_isDiscountPercent, _isDiscountPercent],
                        onPressed: (i) => setState(() => _isDiscountPercent = i == 1),
                        borderRadius: BorderRadius.circular(8),
                        selectedColor: Colors.white,
                        fillColor: accent,
                        color: textMuted,
                        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                        children: const [Text('₹'), Text('%')],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _advanceCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(color: textPrimary, fontSize: 13),
                          decoration: dec('Advance Paid (₹)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _summaryRow('Total Tax (GST)', '₹${_gstAmount.toStringAsFixed(2)}', textMuted, textPrimary),
                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _excludeGst,
                          activeColor: accent,
                          onChanged: (v) => setState(() => _excludeGst = v ?? false),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text('Exclude GST', style: TextStyle(color: textMuted, fontSize: 12)),
                    ],
                  ),
                  _summaryRow('Advance Paid', '₹${_advancePaid.toStringAsFixed(2)}', textMuted, const Color(0xFF16A34A)),
                  _summaryRow('Balance Due', '₹${_balanceDue.toStringAsFixed(2)}', textMuted, accent, bold: true),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Cash', 'UPI', 'Card'].map((mode) {
                      final selected = _paymentMode == mode;
                      return ChoiceChip(
                        label: Text(mode),
                        selected: selected,
                        onSelected: (_) => setState(() => _paymentMode = mode),
                        selectedColor: accent,
                        backgroundColor: fieldBg,
                        labelStyle: TextStyle(color: selected ? Colors.white : textPrimary, fontSize: 12),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Grand Total', style: TextStyle(color: accent, fontSize: 14, fontWeight: FontWeight.w700)),
                        Text('₹${_netTotal.toStringAsFixed(2)}', style: const TextStyle(color: accent, fontSize: 15, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: widget.items.isEmpty || _nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty
                    ? null
                    : () => widget.onConfirmBooking(
                          patientName: _nameCtrl.text.trim(),
                          phone: _phoneCtrl.text.trim(),
                          age: _ageCtrl.text.trim(),
                          gender: _gender,
                          doctor: _doctorCtrl.text.trim(),
                          netTotal: _netTotal,
                          advancePaid: _advancePaid,
                          balanceDue: _balanceDue,
                          paymentMode: _paymentMode,
                        ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Confirm Booking & Print Receipt', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, Color lColor, Color vColor, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: lColor, fontSize: 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
          Text(value, style: TextStyle(color: vColor, fontSize: 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w600)),
        ],
      ),
    );
  }
}
