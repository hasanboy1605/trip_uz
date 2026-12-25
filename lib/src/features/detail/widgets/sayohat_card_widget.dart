import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:like_button/like_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/core/router/app_router.dart';
import 'package:trip_uz/src/features/detail/widgets/rasm_widget.dart';
import 'package:trip_uz/src/features/favorite/cubit/like_cubit.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
class SayohatCardWidget extends StatelessWidget {
  const SayohatCardWidget({super.key, required this.trip});
  final Trip trip;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    final panel = dark ? AppColors.panel : AppColors.white;
    final iconColor = dark ? AppColors.white : AppColors.black;
    final isFlight = trip.kind == 'flight';
    final route = '${trip.origin} → ${trip.destination}';
    return Card(
      color: panel,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRouter.detail, arguments: trip),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: RasmWidget(trip: trip, height: 192),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 68,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      decoration: ShapeDecoration(color: panel, shape: const StadiumBorder()),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isFlight ? LucideIcons.plane : LucideIcons.map,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              isFlight ? 'Aviachipta' : 'Tur paket',
                              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: BlocSelector<LikeCubit, LikeState, bool>(
                    selector: (state) => state.contains(trip),
                    builder: (context, isLiked) => Material(
                      color: panel,
                      shape: const CircleBorder(),
                      child: Semantics(
                        label: 'Sevimlilar',
                        button: true,
                        selected: isLiked,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: LikeButton(
                            circleColor: const CircleColor(
                              start: AppColors.red,
                              end: AppColors.danger,
                            ),
                            bubblesColor: const BubblesColor(
                              dotPrimaryColor: AppColors.red,
                              dotSecondaryColor: AppColors.danger,
                              dotThirdColor: AppColors.red,
                              dotLastColor: AppColors.danger,
                            ),
                            size: 26,
                            isLiked: isLiked,
                            onTap: (_) async {
                              final cubit = context.read<LikeCubit>();
                              await cubit.toggle(trip);
                              return cubit.state.contains(trip);
                            },
                            likeBuilder: (liked) => Icon(
                              liked ? Icons.favorite : LucideIcons.heart,
                              color: liked ? AppColors.red : iconColor,
                              size: 21,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.title,
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  if (trip.title != route) ...[
                    const SizedBox(height: 5),
                    Text(route, style: GoogleFonts.poppins(fontSize: 14)),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${Trip.sana(trip.start)}  •  ${trip.provider}',
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        child: Text(
                          '${trip.price} ${trip.currency}',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
