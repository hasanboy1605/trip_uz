import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/detail/widgets/sayohat_card_widget.dart';
import 'package:trip_uz/src/features/favorite/cubit/like_cubit.dart';
class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final tickets = context.watch<LikeCubit>().state.tickets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(22),
          child: Text(
            'Chiptalarim',
            style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: tickets.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 16,
                      children: [
                        Icon(LucideIcons.ticket, size: 48, color: AppColors.primary),
                        Text('Hozircha chiptalaringiz yo‘q', textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(18),
                  itemCount: tickets.length,
                  itemBuilder: (_, index) =>
                      SayohatCardWidget(key: ValueKey(tickets[index].id), trip: tickets[index]),
                ),
        ),
      ],
    );
  }
}
