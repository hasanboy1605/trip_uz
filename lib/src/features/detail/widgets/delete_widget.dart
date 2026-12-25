import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/detail/cubit/detail_cubit.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
class DeleteWidget extends StatelessWidget {
  const DeleteWidget({
    super.key,
    required this.trip,
    required this.detail,
    required this.deleteStyle,
  });
  final Trip trip;
  final DetailCubit detail;
  final ButtonStyle deleteStyle;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    final foreground = dark ? AppColors.white : AppColors.black;
    return BlocConsumer<DetailCubit, DetailState>(
      bloc: detail,
      listenWhen: (_, state) => state is DetailDeletedState || state is DetailErrorState,
      listener: (_, state) => Navigator.pop(context, state),
      builder: (_, state) {
        final deleting = state is DetailLoadingState;
        return PopScope(
          canPop: !deleting,
          child: AlertDialog(
            backgroundColor: dark ? AppColors.panel : AppColors.white,
            title: const Text('Sayohatlardan o‘chirilsinmi?'),
            content: Text(
              '«${trip.title}» barcha foydalanuvchilarning sayohatlar ro‘yxatidan o‘chadi.',
            ),
            actions: [
              TextButton(
                style: TextButton.styleFrom(foregroundColor: foreground),
                onPressed: deleting ? null : () => Navigator.pop(context),
                child: const Text('Bekor qilish'),
              ),
              FilledButton(
                style: deleteStyle,
                onPressed: deleting ? null : () => detail.delete(trip.id),
                child: deleting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2.5,
                          semanticsLabel: 'O‘chirilmoqda',
                        ),
                      )
                    : const Text('O‘chirish'),
              ),
            ],
          ),
        );
      },
    );
  }
}
