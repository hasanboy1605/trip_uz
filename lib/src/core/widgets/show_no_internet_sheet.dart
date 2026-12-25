import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:open_settings_plus/open_settings_plus.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/home/cubit/home_cubit.dart';
Future<void> showNoInternetSheet(
  BuildContext context,
  HomeCubit cubit, {
  required bool offline,
}) async {
  final dark = Theme.brightnessOf(context) == Brightness.dark;
  final settings = kIsWeb ? null : OpenSettingsPlus.build();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: dark ? AppColors.panel : AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => BlocConsumer<HomeCubit, HomeState>(
      bloc: cubit,
      listenWhen: (previous, current) =>
          previous is HomeLoadingState &&
          (current is HomeSuccessState || current is HomeErrorState && !current.networkError),
      listener: (_, _) {
        if (ModalRoute.of(ctx)?.isCurrent == true) Navigator.pop(ctx);
      },
      builder: (_, state) {
        final busy = state is HomeLoadingState;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary.withValues(alpha: .14),
                      child: const Icon(Icons.wifi_off_rounded, size: 30, color: AppColors.primary),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded, semanticLabel: 'Yopish'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  offline ? 'Internet mavjud emas' : 'Ulanish uzildi',
                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ulanishni tekshirib, qayta urinib ko‘ring. Chiptalarim va Sevimlilar internetsiz ham ishlaydi.',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    height: 1.5,
                    color: dark ? AppColors.muted : AppColors.hint,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: AppColors.primary,
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: busy ? null : cubit.getData,
                  child: busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                        )
                      : Text(
                          'Qayta urinish',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                ),
                if (settings != null) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: dark ? AppColors.white : AppColors.black,
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      try {
                        if (settings is OpenSettingsPlusAndroid && await settings.wifi()) return;
                        if (settings is OpenSettingsPlusIOS && await settings.wifi()) return;
                      } catch (_) {}
                      if (ctx.mounted && context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sozlamalarni ochib bo‘lmadi.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.settings_outlined, size: 20),
                    label: Text('Sozlamalar', style: GoogleFonts.poppins()),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
}
