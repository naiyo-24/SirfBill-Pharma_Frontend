import 'package:flutter/material.dart';

Future<void> showBookingSuccessDialog({
  required BuildContext context,
  required bool isDark,
  required String patientName,
  required int itemCount,
  required double netTotal,
  required double advancePaid,
  required double balanceDue,
  required String paymentMode,
}) {
  final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
  final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
  final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 28),
          const SizedBox(width: 10),
          Text('Booking Confirmed', style: TextStyle(color: textPrimary, fontSize: 18)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Patient: $patientName', style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Tests / Packages: $itemCount', style: TextStyle(color: textMuted)),
          const Divider(height: 20),
          _row('Net Total', '₹${netTotal.toStringAsFixed(2)}', textMuted, textPrimary),
          _row('Advance Paid ($paymentMode)', '₹${advancePaid.toStringAsFixed(2)}', textMuted, const Color(0xFF16A34A)),
          _row('Balance Due', '₹${balanceDue.toStringAsFixed(2)}', textMuted, const Color(0xFFEA580C)),
        ],
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.of(ctx).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEA580C),
            foregroundColor: Colors.white,
          ),
          child: const Text('Done'),
        ),
      ],
    ),
  );
}

Widget _row(String label, String value, Color labelColor, Color valueColor) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: labelColor, fontSize: 13)),
        Text(value, style: TextStyle(color: valueColor, fontSize: 13, fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
