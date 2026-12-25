import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/profile/cubit/image_cubit.dart';
import 'package:trip_uz/src/features/profile/widgets/image_widget.dart';
class PickImageWidget extends StatelessWidget {
  const PickImageWidget({super.key, required this.state});
  final ImageState state;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    return Material(
      color: dark ? AppColors.field : AppColors.input,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: dark ? AppColors.muted : AppColors.inputBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: state.busy
                ? null
                : () async {
                    final gallery = await ImageWidget.choose(context);
                    if (gallery != null && context.mounted) {
                      await context.read<ImageCubit>().pick(gallery);
                    }
                  },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (state.picking)
                    const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                    )
                  else
                    const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      state.draft == null ? 'Rasm qo‘shish' : 'Rasmni almashtirish',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: dark ? AppColors.white : AppColors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (state.draft != null)
            InkWell(
              onTap: () => showDialog<void>(
                context: context,
                builder: (ctx) => Dialog(
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      InteractiveViewer(child: Image.memory(state.draft!, width: double.infinity)),
                      Positioned(
                        right: 6,
                        top: 6,
                        child: IconButton.filledTonal(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(LucideIcons.x),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Image.memory(
                    state.draft!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  const Padding(
                    padding: EdgeInsets.all(10),
                    child: CircleAvatar(
                      backgroundColor: AppColors.canvas,
                      child: Icon(LucideIcons.expand, color: AppColors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          if (state.draft != null)
            TextButton.icon(
              onPressed: state.busy ? null : context.read<ImageCubit>().reset,
              style: TextButton.styleFrom(
                foregroundColor: dark ? AppColors.lightError : AppColors.danger,
              ),
              icon: const Icon(LucideIcons.trash2, size: 18),
              label: const Text('Rasmni olib tashlash'),
            ),
        ],
      ),
    );
  }
}
