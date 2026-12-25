import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/detail/cubit/detail_cubit.dart';
import 'package:trip_uz/src/features/home/cubit/home_cubit.dart';
class SupportTile extends StatelessWidget {
  const SupportTile({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    return Column(
      children: [
        for (final item in [
          ('Aloqa', LucideIcons.phone, () => _aloqa(context), AppColors.blue),
          ('Yordam', LucideIcons.circleHelp, null, AppColors.orange),
          ('Ilova haqida', LucideIcons.info, null, AppColors.purple),
        ])
          Card(
            color: dark ? AppColors.panel : AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              minTileHeight: 72,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: item.$4, borderRadius: BorderRadius.circular(13)),
                child: Icon(item.$2, color: AppColors.white, size: 22),
              ),
              title: Text(
                item.$1,
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              subtitle: item.$2 != LucideIcons.info
                  ? null
                  : FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (_, snapshot) => Text(
                        snapshot.hasData
                            ? 'Versiya ${snapshot.data!.version}'
                            : snapshot.hasError
                            ? 'Versiya aniqlanmadi'
                            : 'Versiya…',
                      ),
                    ),
              trailing: item.$3 == null
                  ? null
                  : Icon(
                      LucideIcons.chevronRight,
                      color: dark ? AppColors.muted : AppColors.hint,
                      size: 20,
                    ),
              onTap: item.$3,
            ),
          ),
      ],
    );
  }
  void _aloqa(BuildContext context) {
    showModalBottomSheet<void>(
      backgroundColor: Theme.brightnessOf(context) == Brightness.dark
          ? AppColors.panel
          : AppColors.white,
      context: context,
      showDragHandle: true,
      builder: (_) => BlocBuilder<HomeCubit, HomeState>(
        bloc: context.read<HomeCubit>(),
        builder: (ctx, state) {
          final contacts = {
            for (final trip in state.trips)
              if (trip.contactPhone.isNotEmpty) (trip.provider, trip.contactPhone),
          };
          final call = context.read<DetailCubit>().call;
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              children: [
                Text(
                  'Aloqa',
                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w500),
                ),
                if (contacts.isEmpty) const ListTile(title: Text('Telefon raqamlari mavjud emas')),
                for (final (name, phone) in contacts)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(name),
                    subtitle: Text(phone),
                    onTap: () => call(phone),
                    trailing: IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                      ),
                      icon: const Icon(LucideIcons.phone, size: 20, semanticLabel: 'Qo‘ng‘iroq'),
                      onPressed: () => call(phone),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
