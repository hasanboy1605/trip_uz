import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
class TripInfoWidget extends StatelessWidget {
  const TripInfoWidget({super.key, required this.trip});
  final Trip trip;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final phone = trip.contactPhone;
    return Card(
      margin: EdgeInsets.zero,
      color: dark ? AppColors.panel : AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: ListTileTheme.merge(
          iconColor: AppColors.primary,
          subtitleTextStyle: GoogleFonts.poppins(
            textStyle: theme.textTheme.bodyMedium,
            color: dark ? AppColors.muted : AppColors.hint,
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(LucideIcons.mapPin),
                title: Text(trip.origin),
                subtitle: Text(Trip.sana(trip.start)),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(LucideIcons.flag),
                title: Text(trip.destination),
                subtitle: trip.kind == 'flight' || trip.end.isEmpty
                    ? null
                    : Text(Trip.sana(trip.end)),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(LucideIcons.building2),
                title: Text(trip.provider),
                subtitle: phone.isEmpty ? null : Text(phone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
