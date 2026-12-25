import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
class ImageWidget extends StatelessWidget {
  const ImageWidget({super.key});
  static Future<bool?> choose(BuildContext context) =>
      showDialog<bool>(context: context, builder: (_) => const ImageWidget());
  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Theme.brightnessOf(context) == Brightness.dark
        ? AppColors.panel
        : AppColors.white,
    title: const Text('Rasm tanlash'),
    scrollable: true,
    contentPadding: const EdgeInsets.all(12),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (icon, title, gallery) in const [
          (LucideIcons.image, 'Galereya', true),
          (LucideIcons.folderOpen, 'Fayldan', false),
        ])
          ListTile(
            leading: Icon(icon, color: AppColors.primary),
            title: Text(title),
            onTap: () => Navigator.pop(context, gallery),
          ),
      ],
    ),
  );
}
