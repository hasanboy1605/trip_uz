import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
class CategoryWidget extends StatelessWidget {
  const CategoryWidget({super.key, required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;
  static const _categories = {'all': 'Hammasi', 'flight': 'Aviachiptalar', 'tour': 'Tur paketlar'};
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final entry in _categories.entries)
          Semantics(
            button: true,
            selected: selected == entry.key,
            child: Material(
              color: selected == entry.key
                  ? AppColors.primary
                  : dark
                  ? AppColors.field
                  : AppColors.input,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => onSelected(entry.key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Text(
                    entry.value,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: selected == entry.key || dark ? AppColors.white : AppColors.black,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
