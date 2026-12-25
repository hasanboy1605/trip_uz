import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
class InputWidget extends StatelessWidget {
  const InputWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    final hint = dark ? AppColors.muted : AppColors.hint;
    return TextField(
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        filled: true,
        fillColor: dark ? AppColors.field : AppColors.input,
        hintStyle: GoogleFonts.poppins(color: hint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        hintText: 'Shahar yoki yo‘nalish',
        prefixIcon: Icon(LucideIcons.search, color: hint),
      ),
    );
  }
}
