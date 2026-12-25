import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:toastification/toastification.dart';
import 'package:trip_uz/src/features/detail/cubit/detail_cubit.dart';
import 'package:trip_uz/src/features/favorite/cubit/like_cubit.dart';
import 'package:trip_uz/src/features/home/cubit/home_cubit.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
class ActionWidget extends StatelessWidget {
  const ActionWidget.contacts({super.key, required this.trip}) : onDelete = null;
  const ActionWidget({super.key, required this.trip, required this.onDelete});
  final Trip trip;
  final ValueChanged<ButtonStyle>? onDelete;
  @override
  Widget build(BuildContext context) {
    final delete = onDelete;
    if (delete == null) return _contacts(context);
    final purchased = context.select(
      (LikeCubit cubit) => cubit.state.tickets.any((item) => item.id == trip.id),
    );
    final available = context.select(
      (HomeCubit cubit) => cubit.state.trips.any((item) => item.id == trip.id),
    );
    if (!available && !purchased) return const SizedBox.shrink();
    ButtonStyle buttonStyle(Color color) => FilledButton.styleFrom(
      backgroundColor: color,
      disabledBackgroundColor: color,
      disabledForegroundColor: AppColors.white,
      minimumSize: const Size(64, 48),
      foregroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
    );
    final deleteStyle = buttonStyle(AppColors.danger);
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: FilledButton.icon(
            style: buttonStyle(AppColors.blue),
            icon: Icon(purchased ? LucideIcons.check : LucideIcons.ticket, size: 18),
            label: Text(purchased ? 'Qo‘shildi' : 'Sotib olish'),
            onPressed: purchased ? null : () => context.read<LikeCubit>().buy(trip),
          ),
        ),
        if (available)
          Expanded(
            child: FilledButton.icon(
              style: deleteStyle,
              icon: const Icon(LucideIcons.trash2, size: 18),
              label: const Text('O‘chirish'),
              onPressed: () => delete(deleteStyle),
            ),
          ),
      ],
    );
  }
  Widget _contacts(BuildContext context) {
    final phone = trip.contactPhone.isEmpty ? DetailCubit.supportPhone.trim() : trip.contactPhone;
    final actionStyle = FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      minimumSize: const Size(64, 48),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        spacing: 10,
        children: [
          if (trip.map.trim().isNotEmpty)
            Expanded(
              child: FilledButton.icon(
                style: actionStyle,
                onPressed: () => context.read<DetailCubit>().openUrl(trip.map),
                icon: const Icon(LucideIcons.map, size: 19),
                label: const Text('Xarita'),
              ),
            ),
          Expanded(
            child: FilledButton.icon(
              style: actionStyle,
              onPressed: () {
                if (phone.isEmpty) {
                  final dark = Theme.brightnessOf(context) == Brightness.dark;
                  final foreground = dark ? AppColors.white : AppColors.black;
                  toastification.show(
                    context: context,
                    type: ToastificationType.info,
                    style: ToastificationStyle.flat,
                    title: const Text('Telefon raqami kiritilmagan.'),
                    backgroundColor: dark ? AppColors.panel : AppColors.white,
                    foregroundColor: foreground,
                    icon: Icon(Icons.info_outline, size: 25, color: foreground),
                    autoCloseDuration: const Duration(seconds: 4),
                    alignment: Alignment.topCenter,
                    showProgressBar: false,
                    borderRadius: BorderRadius.circular(18),
                  );
                  return;
                }
                context.read<DetailCubit>().call(phone);
              },
              icon: const Icon(LucideIcons.phone, size: 19),
              label: const Text('Qo‘ng‘iroq'),
            ),
          ),
        ],
      ),
    );
  }
}
