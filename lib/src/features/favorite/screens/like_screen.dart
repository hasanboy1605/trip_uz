import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/detail/widgets/sayohat_card_widget.dart';
import 'package:trip_uz/src/features/favorite/cubit/like_cubit.dart';
class LikeScreen extends StatelessWidget {
  const LikeScreen({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.all(22),
        child: Text(
          'Sevimlilar',
          style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      Expanded(
        child: BlocBuilder<LikeCubit, LikeState>(
          builder: (context, state) {
            final items = state.favorites;
            if (items.isEmpty && state is LikeLoadingState) {
              return Center(
                child: LoadingAnimationWidget.flickr(
                  leftDotColor: AppColors.primary,
                  rightDotColor: AppColors.blue,
                  size: 40,
                ),
              );
            }
            if (items.isEmpty && state is LikeErrorState) {
              return Center(
                child: TextButton(
                  onPressed: () => context.read<LikeCubit>().refresh(),
                  child: Text(
                    'Qayta urinish',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ),
              );
            }
            if (items.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 16,
                    children: [
                      const Icon(LucideIcons.heart, size: 48, color: AppColors.primary),
                      Text(
                        'Sevimlilarga qo‘shing',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: items.length,
              itemBuilder: (_, index) =>
                  SayohatCardWidget(key: ValueKey(items[index].id), trip: items[index]),
            );
          },
        ),
      ),
    ],
  );
}
