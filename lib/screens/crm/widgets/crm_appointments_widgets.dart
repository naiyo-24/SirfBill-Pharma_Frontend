import 'package:flutter/material.dart';
import '../../../models/crm_models.dart';

// --- CRM Appointments List ---
class CrmAppointmentsList extends StatelessWidget {
  final List<CrmAppointment> appointments;
  final CrmAppointment? selectedAppointment;
  final ValueChanged<CrmAppointment> onSelectAppointment;

  const CrmAppointmentsList({
    super.key,
    required this.appointments,
    required this.selectedAppointment,
    required this.onSelectAppointment,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'Confirmed':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Completed':
        return Colors.blue;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('No appointments found', style: TextStyle(color: Color(0xFF64748B))),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: appointments.length,
        separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
        itemBuilder: (context, index) {
          final a = appointments[index];
          final isSelected = selectedAppointment?.id == a.id;
          final color = _statusColor(a.status);
          return InkWell(
            onTap: () => onSelectAppointment(a),
            child: Container(
              color: isSelected ? const Color(0xFFF3E8FF).withValues(alpha: 0.4) : null,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.patientName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text('${a.doctorName} • ${a.appointmentType}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('${a.date}\n${a.time}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(a.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- CRM Appointment Detail Card ---
class CrmAppointmentDetailCard extends StatelessWidget {
  final CrmAppointment? appointment;

  const CrmAppointmentDetailCard({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    if (appointment == null) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('Select an appointment to view details', style: TextStyle(color: Color(0xFF64748B))),
        ),
      );
    }

    final a = appointment!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(a.patientName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 4),
          Text('${a.patientPhone} • ${a.appointmentType}', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
          const Divider(height: 24),
          Text('Doctor: ${a.doctorName}', style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
          Text('Date: ${a.date}', style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
          Text('Time: ${a.time}', style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
          Text('Status: ${a.status}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
