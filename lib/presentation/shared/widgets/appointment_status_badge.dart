import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/appointment_model.dart';

class AppointmentStatusBadge extends StatelessWidget {
  const AppointmentStatusBadge({required this.appointment, super.key});

  final AppointmentModel appointment;

  @override
  Widget build(BuildContext context) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';

    if (appointment.isMissed) {
      return Text(
        isTr ? 'Yanıtsız' : 'Lapsed',
        style: const TextStyle(color: Colors.grey),
      );
    }

    final (label, color) = switch (appointment.status) {
      AppointmentStatus.pending =>
        (isTr ? 'Beklemede' : 'Pending', Colors.orangeAccent),
      AppointmentStatus.approved =>
        (isTr ? 'Onaylandı' : 'Approved', Colors.green),
      AppointmentStatus.rejected =>
        (isTr ? 'Reddedildi' : 'Denied', Colors.red),
      AppointmentStatus.cancelled =>
        (isTr ? 'İptal Edildi' : 'Cancelled', AppColors.primary),
      AppointmentStatus.expired =>
        (isTr ? 'Yanıtsız' : 'Lapsed', Colors.grey),
    };
    return Text(label, style: TextStyle(color: color));
  }
}
