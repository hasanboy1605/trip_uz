import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:toastification/toastification.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/core/utils/hive_service.dart';
import 'package:trip_uz/src/features/profile/cubit/image_cubit.dart';
import 'package:trip_uz/src/features/profile/widgets/edit_profile_widget.dart';
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: BlocProvider(
        create: (_) => ImageCubit()..load(),
        child: BlocConsumer<ImageCubit, ImageState>(
          listenWhen: (previous, state) =>
              !previous.busy && previous.error != state.error && state.error != null,
          listener: (context, state) => toastification.show(
            context: context,
            type: ToastificationType.error,
            style: ToastificationStyle.flat,
            title: Text(state.error!),
            autoCloseDuration: const Duration(seconds: 4),
          ),
          builder: (context, state) => ValueListenableBuilder(
            valueListenable: HiveService.box.listenable(keys: const ['ism']),
            builder: (context, box, _) {
              final photo = state.photo;
              final name = box.get('ism', defaultValue: 'Sayohatchi') as String;
              return Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary,
                    backgroundImage: photo == null ? null : MemoryImage(photo),
                    child: photo == null
                        ? const Icon(Icons.person_rounded, size: 68, color: AppColors.white)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Trip_uz',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: dark ? AppColors.muted : AppColors.hint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: state.busy ? null : () => EditProfileWidget.show(context, name),
                    icon: const Icon(
                      LucideIcons.pencil,
                      size: 20,
                      semanticLabel: 'Profilni tahrirlash',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
