import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
class DetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DetailAppBar({super.key});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    final color = isDark ? AppColors.white : AppColors.black;
    return AppBar(
      backgroundColor: isDark ? AppColors.canvas : AppColors.lightCanvas,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: true,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: IconButton.filled(
          onPressed: () => Navigator.maybePop(context),
          style: IconButton.styleFrom(
            backgroundColor: isDark ? AppColors.panel : AppColors.white,
          ),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: color,
          ),
        ),
      ),
      title: Text(
        'Sayohat tafsilotlari',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
