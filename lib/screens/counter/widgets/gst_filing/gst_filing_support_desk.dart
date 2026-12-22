import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// --- GST Filing Support Desk Card ---
class GstFilingSupportDesk extends StatelessWidget {
  final bool isDark;

  const GstFilingSupportDesk({super.key, required this.isDark});

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse(
      'https://wa.me/918100463128?text=${Uri.encodeComponent('Hi SirfBill GST Filing Desk, I need help with GST Return Filing / Bill Upload. Please assist.')}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openDialer() async {
    await launchUrl(Uri.parse('tel:+918100463128'));
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final whatsappBtn = ElevatedButton.icon(
      onPressed: _openWhatsApp,
      icon: const Icon(Icons.chat_rounded, size: 16),
      label: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Text('WhatsApp Inquiry'),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF16A34A),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );

    final callColor =
        isDark ? const Color(0xFF4ADE80) : const Color(0xFF166534);
    final callBtn = OutlinedButton.icon(
      onPressed: _openDialer,
      icon: Icon(Icons.call_rounded, size: 16, color: callColor),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'Call: +91 8100463128',
          style: TextStyle(fontWeight: FontWeight.w700, color: callColor),
        ),
      ),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: callColor),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          if (isMobile) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need Help? SirfBill GST Filing Desk',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Reach Out To Our Tax Experts For GST Return Filing, Bill Upload Help, Or General Enquiries.',
                  style: TextStyle(fontSize: 12, color: subColor),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: whatsappBtn),
                    const SizedBox(width: 10),
                    Expanded(child: callBtn),
                  ],
                ),
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Need Help? SirfBill GST Filing Desk',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Reach Out To Our Tax Experts For GST Return Filing, Bill Upload Help, Or General Enquiries.',
                      style: TextStyle(fontSize: 12, color: subColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  whatsappBtn,
                  const SizedBox(width: 10),
                  callBtn,
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
