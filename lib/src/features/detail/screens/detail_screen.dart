import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:toastification/toastification.dart';
import 'package:trip_uz/src/features/detail/cubit/detail_cubit.dart';
import 'package:trip_uz/src/features/detail/widgets/action_widget.dart';
import 'package:trip_uz/src/features/detail/widgets/delete_widget.dart';
import 'package:trip_uz/src/features/detail/widgets/detail_app_bar.dart';
import 'package:trip_uz/src/features/detail/widgets/rasm_widget.dart';
import 'package:trip_uz/src/features/detail/widgets/trip_info_widget.dart';
import 'package:trip_uz/src/features/home/cubit/home_cubit.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.trip});
  final Trip trip;
  @override
  Widget build(BuildContext context) {
    final description = trip.description.trim();
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: dark ? AppColors.canvas : AppColors.lightCanvas,
      appBar: const DetailAppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: RasmWidget(trip: trip, height: 240),
                ),
                const SizedBox(height: 22),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: Text(
                        trip.title,
                        style: GoogleFonts.poppins(
                          textStyle: text.titleLarge,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .42),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Narxi ${trip.price} ${trip.currency}',
                            maxLines: 1,
                            style: GoogleFonts.poppins(
                              textStyle: text.titleMedium,
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TripInfoWidget(trip: trip),
                ActionWidget.contacts(trip: trip),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Tavsif',
                    style: GoogleFonts.poppins(
                      textStyle: text.titleMedium,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      textStyle: text.bodyLarge,
                      color: dark ? AppColors.muted : AppColors.hint,
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                ActionWidget(trip: trip, onDelete: (style) => _delete(context, style)),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Future<void> _delete(BuildContext context, ButtonStyle deleteStyle) async {
    final detail = context.read<DetailCubit>();
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    final foreground = dark ? AppColors.white : AppColors.black;
    final result = await showDialog<DetailState>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DeleteWidget(trip: trip, detail: detail, deleteStyle: deleteStyle),
    );
    if (result == null || !context.mounted) return;
    final ok = result is DetailDeletedState;
    toastification.show(
      context: context,
      type: ok ? ToastificationType.success : ToastificationType.error,
      style: ToastificationStyle.flat,
      title: Text(result is DetailErrorState ? result.message : 'Sayohatlardan o‘chirildi'),
      backgroundColor: dark ? AppColors.panel : AppColors.white,
      foregroundColor: foreground,
      icon: Icon(
        ok ? Icons.check_circle_outline : Icons.error_outline,
        size: 25,
        color: foreground,
      ),
      autoCloseDuration: const Duration(seconds: 4),
      alignment: Alignment.topCenter,
      showProgressBar: false,
      borderRadius: BorderRadius.circular(18),
    );
    if (ok) {
      context.read<HomeCubit>().removeTrip(trip.id);
      Navigator.pop(context);
    }
  }
}
