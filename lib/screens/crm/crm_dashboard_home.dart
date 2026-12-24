import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/responsive.dart';
import 'widgets/crm_home_widgets.dart';

class CrmDashboardHome extends StatelessWidget {
  const CrmDashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final stats = [
      const CrmStatCard(title: 'Total Patients', value: '1,248', subtitle: '+14% this month', icon: Icons.people_outline, bgColor: Color(0xFFF3E8FF), iconColor: Color(0xFF7C3AED)),
      const CrmStatCard(title: 'Appointments', value: '42', subtitle: 'Today\'s schedule', icon: Icons.calendar_month_outlined, bgColor: Color(0xFFEFF6FF), iconColor: Color(0xFF2563EB)),
      const CrmStatCard(title: 'Prescriptions', value: '318', subtitle: '+9% this week', icon: Icons.edit_document, bgColor: Color(0xFFDCFCE7), iconColor: Color(0xFF16A34A)),
      const CrmStatCard(title: 'Pending Orders', value: '19', subtitle: 'Clinic & Lab', icon: Icons.shopping_cart_outlined, bgColor: Color(0xFFFFF7ED), iconColor: Color(0xFFEA580C)),
    ];

    final actions = [
      CrmQuickActionCard(title: 'Patients', subtitle: 'Manage patient records', icon: Icons.people_outline, color: const Color(0xFF7C3AED), onTap: () => context.go('/crm/patients')),
      CrmQuickActionCard(title: 'Appointments', subtitle: 'Schedule & track visits', icon: Icons.calendar_month_outlined, color: const Color(0xFF2563EB), onTap: () => context.go('/crm/appointments')),
      CrmQuickActionCard(title: 'Prescriptions', subtitle: 'Create & print Rx', icon: Icons.edit_document, color: const Color(0xFF16A34A), onTap: () => context.go('/crm/prescriptions')),
      CrmQuickActionCard(title: 'Send to Lab', subtitle: 'Refer tests to Lab', icon: Icons.send, color: const Color(0xFFEA580C), onTap: () => context.go('/crm/send-to-lab')),
    ];

    const appointmentsTable = CrmTableCard(
      title: 'Recent Appointments',
      headers: ['PATIENT', 'DOCTOR', 'TIME', 'STATUS'],
      rows: [
        ['Rahul Sharma', 'Dr. Sen', '10:30 AM', 'Confirmed'],
        ['Anita Das', 'Dr. Roy', '11:15 AM', 'Pending'],
        ['Vikram Patel', 'Dr. Sen', '12:00 PM', 'Completed'],
      ],
    );

    const ordersTable = CrmTableCard(
      title: 'Recent Orders',
      headers: ['ORDER ID', 'PATIENT', 'AMOUNT', 'STATUS'],
      rows: [
        ['ORD-1024', 'Rahul Sharma', '₹1,240', 'Paid'],
        ['ORD-1025', 'Meera Joshi', '₹860', 'Pending'],
      ],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE9D5FF)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Clinic & Patient CRM', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  SizedBox(height: 4),
                  Text('Manage patients, appointments, prescriptions, and lab referrals', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (isDesktop)
              Row(children: stats.map((s) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: s))).toList())
            else
              Column(children: stats.map((s) => Padding(padding: const EdgeInsets.only(bottom: 12), child: s)).toList()),
            const SizedBox(height: 24),
            if (isDesktop)
              Row(children: actions.map((a) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: a))).toList())
            else
              Column(children: actions.map((a) => Padding(padding: const EdgeInsets.only(bottom: 12), child: a)).toList()),
            const SizedBox(height: 24),
            if (isDesktop)
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: appointmentsTable),
                  SizedBox(width: 16),
                  Expanded(child: ordersTable),
                  SizedBox(width: 16),
                  Expanded(child: CrmRevenueCard()),
                ],
              )
            else
              const Column(children: [appointmentsTable, SizedBox(height: 16), ordersTable, SizedBox(height: 16), CrmRevenueCard()]),
          ],
        ),
      ),
    );
  }
}
