import 'package:animate_do/animate_do.dart' show FadeInUp;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/detail/widgets/sayohat_card_widget.dart';
import 'package:trip_uz/src/features/home/cubit/home_cubit.dart';
class SayohatListWidget extends StatelessWidget {
  const SayohatListWidget({super.key, required this.state, required this.onRetry});
  final HomeState state;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    final visible = state.visible;
    final current = state;
    final failed = current is HomeErrorState;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Mashhur yo‘nalishlar',
          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        if (state is HomeLoadingState)
          Shimmer.fromColors(
            baseColor: dark ? AppColors.panel : AppColors.white,
            highlightColor: dark ? AppColors.field : AppColors.input,
            child: const Card(child: SizedBox(height: 260)),
          )
        else if (failed || visible.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                Icon(
                  failed ? LucideIcons.cloudOff : LucideIcons.searchX,
                  size: 48,
                  color: AppColors.primary,
                ),
                Text(
                  failed
                      ? 'API bilan aloqa o‘rnatilmadi.\n${current.errorText}'
                      : 'Mos yo‘nalish topilmadi.',
                  textAlign: TextAlign.center,
                ),
                if (failed)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      minimumSize: const Size(64, 48),
                    ),
                    onPressed: onRetry,
                    child: const Text('Qayta urinish'),
                  ),
              ],
            ),
          )
        else
          ...visible.map(
            (trip) => FadeInUp(
              key: ValueKey(trip.id),
              duration: const Duration(milliseconds: 350),
              from: 18,
              child: SayohatCardWidget(trip: trip),
            ),
          ),
      ],
    );
  }
}
