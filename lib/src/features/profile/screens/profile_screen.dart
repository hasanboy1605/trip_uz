import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:toastification/toastification.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/core/utils/hive_service.dart';
import 'package:trip_uz/src/features/profile/widgets/profile_card.dart';
import 'package:trip_uz/src/features/profile/widgets/support_tile.dart';
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    return ListView(
      children: [
        const SizedBox(height: 24),
        Center(
          child: Text(
            'Profil',
            style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
        const ProfileCard(),
        Card(
          color: dark ? AppColors.panel : AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            activeTrackColor: AppColors.primary,
            activeThumbColor: AppColors.white,
            value: HiveService.box.get('darkMode', defaultValue: true) == true,
            onChanged: (value) => _save(context, value),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            secondary: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(LucideIcons.moon, color: AppColors.white, size: 22),
            ),
            title: Text(
              'Tungi rejim',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SupportTile(),
      ],
    );
  }
  Future<void> _save(BuildContext context, bool value) async {
    try {
      await HiveService.box.put('darkMode', value);
    } catch (_) {
      if (!context.mounted) return;
      final dark = Theme.brightnessOf(context) == Brightness.dark;
      final foreground = dark ? AppColors.white : AppColors.black;
      toastification.show(
        context: context,
        type: ToastificationType.info,
        style: ToastificationStyle.flat,
        title: const Text('Rejim saqlanmadi.'),
        backgroundColor: dark ? AppColors.panel : AppColors.white,
        foregroundColor: foreground,
        icon: Icon(Icons.info_outline, size: 25, color: foreground),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.topCenter,
        showProgressBar: false,
        borderRadius: BorderRadius.circular(18),
      );
    }
  }
}
