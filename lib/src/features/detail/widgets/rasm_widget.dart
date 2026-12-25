import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
class RasmWidget extends StatelessWidget {
  const RasmWidget({super.key, required this.trip, required this.height});
  final Trip trip;
  final double height;
  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: double.infinity,
      height: height,
      color: Theme.brightnessOf(context) == Brightness.dark ? AppColors.field : AppColors.input,
      child: Icon(
        trip.kind == 'flight' ? LucideIcons.planeTakeoff : LucideIcons.mountain,
        size: 60,
        color: AppColors.primary,
      ),
    );
    if (trip.image.isEmpty) return fallback;
    const prefix = 'data:image/jpeg;base64,';
    if (trip.image.startsWith(prefix)) {
      try {
        return Image.memory(
          base64Decode(trip.image.substring(prefix.length)),
          width: double.infinity,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        );
      } on FormatException {
        return fallback;
      }
    }
    return Image.network(
      trip.image,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
