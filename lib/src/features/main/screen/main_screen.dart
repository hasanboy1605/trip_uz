import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:toastification/toastification.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/detail/cubit/detail_cubit.dart';
import 'package:trip_uz/src/features/favorite/cubit/like_cubit.dart';
import 'package:trip_uz/src/features/favorite/screens/like_screen.dart';
import 'package:trip_uz/src/features/home/screens/home_screen.dart';
import 'package:trip_uz/src/features/main/cubit/main_cubit.dart';
import 'package:trip_uz/src/features/profile/screens/profile_screen.dart';
import 'package:trip_uz/src/features/tickets/screens/tickets_screen.dart';
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => MainCubit(), child: const MainView());
}
class MainView extends StatelessWidget {
  const MainView({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    final inactive = dark ? AppColors.muted : AppColors.hint;
    final panel = dark ? AppColors.panel : AppColors.white;
    final index = context.watch<MainCubit>().state.currentIndex;
    final foreground = dark ? AppColors.white : AppColors.black;
    void notice(String message, ToastificationType type, IconData icon, {Color? color}) {
      toastification.show(
        context: context,
        title: Text(message),
        type: type,
        style: ToastificationStyle.flat,
        backgroundColor: panel,
        foregroundColor: foreground,
        icon: Icon(icon, size: 25, color: color ?? foreground),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.topCenter,
        showProgressBar: false,
        borderRadius: BorderRadius.circular(18),
      );
    }
    return MultiBlocListener(
      listeners: [
        BlocListener<LikeCubit, LikeState>(
          listenWhen: (_, state) => state.message.isNotEmpty,
          listener: (context, state) => notice(
            state.message,
            state is LikeErrorState ? ToastificationType.error : ToastificationType.info,
            switch (state.added) {
              true => Icons.favorite,
              false => Icons.favorite_border,
              null => Icons.error_outline,
            },
            color: state.added == true ? AppColors.red : null,
          ),
        ),
        BlocListener<DetailCubit, DetailState>(
          listenWhen: (_, state) => state is DetailLinkErrorState,
          listener: (context, state) =>
              notice('Havolani ochib bo‘lmadi.', ToastificationType.info, Icons.info_outline),
        ),
      ],
      child: Scaffold(
        backgroundColor: dark ? AppColors.canvas : AppColors.lightCanvas,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: IndexedStack(
                index: index,
                children: [
                  TripsScreen(active: index == 0),
                  const TicketsScreen(),
                  const LikeScreen(),
                  const ProfileScreen(),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          height: 74,
          labelTextStyle: WidgetStatePropertyAll(
            GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: MediaQuery.sizeOf(context).width < 360 ? 11 : 12,
            ),
          ),
          backgroundColor: panel,
          indicatorColor: AppColors.primary,
          selectedIndex: index,
          onDestinationSelected: context.read<MainCubit>().changePage,
          destinations: [
            for (final (label, icon, active) in const [
              ('Sayohatlar', LucideIcons.plane, LucideIcons.plane),
              ('Chiptalarim', LucideIcons.ticket, LucideIcons.ticket),
              ('Sevimlilar', LucideIcons.heart, LucideIcons.heart),
              ('Profil', LucideIcons.user, LucideIcons.userRound),
            ])
              NavigationDestination(
                tooltip: '',
                icon: Icon(icon, size: 21, color: inactive),
                selectedIcon: Icon(active, size: 21, color: AppColors.white),
                label: label,
              ),
          ],
        ),
      ),
    );
  }
}
