import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
class SearchWidget extends StatelessWidget {
  const SearchWidget({super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        backgroundColor: Theme.brightnessOf(context) == Brightness.dark
            ? AppColors.field
            : AppColors.input,
        child: const Icon(LucideIcons.plane, color: AppColors.primary),
      ),
      const SizedBox(width: 10),
      Text('Trip_uz', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
    ],
  );
}
