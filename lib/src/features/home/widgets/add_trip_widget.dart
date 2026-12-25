import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, CupertinoDialogAction, showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:toastification/toastification.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/home/cubit/home_cubit.dart';
import 'package:trip_uz/src/features/home/models/trip.dart';
import 'package:trip_uz/src/features/home/widgets/pick_image_widget.dart';
import 'package:trip_uz/src/features/profile/cubit/image_cubit.dart';
class AddTripWidget extends StatefulWidget {
  const AddTripWidget({super.key});
  @override
  State<AddTripWidget> createState() => _AddTripWidgetState();
}
class _AddTripWidgetState extends State<AddTripWidget> {
  final form = GlobalKey<FormState>();
  final data = <String, String>{'phone': ''};
  String kind = 'flight';
  DateTimeRange? dates;
  bool get isFlight => kind == 'flight';
  String get dateLabel {
    final range = dates;
    if (range == null) return isFlight ? 'Jo‘nash sanasi' : 'Boshlanish va tugash sanalari';
    final start = Trip.sana(date(range.start));
    if (isFlight) return 'Jo‘nash · $start';
    return '$start — ${Trip.sana(date(range.end))} · $days kun';
  }
  int get days {
    DateTime utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final range = dates!;
    return utc(range.end).difference(utc(range.start)).inDays.clamp(1, 2000);
  }
  Future<void> pickDates() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final last = DateTime(now.year + 5, now.month, now.day);
    Widget calendar(BuildContext ctx, Widget? child) {
      final theme = Theme.of(ctx);
      return Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            primary: AppColors.primary,
            onPrimary: AppColors.white,
            surface: dark ? AppColors.panel : AppColors.white,
            secondaryContainer: fieldColor,
            onSecondaryContainer: textColor,
          ),
          datePickerTheme: DatePickerTheme.of(ctx).copyWith(
            rangePickerHeaderHeadlineStyle: GoogleFonts.poppins(
              textStyle: theme.textTheme.titleMedium,
            ),
          ),
        ),
        child: child!,
      );
    }
    DateTimeRange? range;
    if (isFlight) {
      final day = await showDatePicker(
        context: context,
        firstDate: now,
        lastDate: last,
        initialDate: dates?.start ?? now,
        builder: calendar,
        helpText: 'Jo‘nash sanasi',
        cancelText: 'Bekor qilish',
        confirmText: 'Tanlash',
      );
      if (day != null) range = DateTimeRange(start: day, end: day);
    } else {
      range = await showDateRangePicker(
        context: context,
        firstDate: now,
        lastDate: last,
        initialDateRange: dates,
        initialEntryMode: DatePickerEntryMode.calendarOnly,
        builder: calendar,
        helpText: 'Tur sanalari',
        saveText: 'Tanlash',
        cancelText: 'Bekor qilish',
      );
    }
    if (mounted && range != null) setState(() => dates = range);
  }
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }
  bool get dark => Theme.brightnessOf(context) == Brightness.dark;
  Color get textColor => dark ? AppColors.white : AppColors.black;
  Color get fieldColor => dark ? AppColors.field : AppColors.input;
  Color get borderColor => dark ? AppColors.muted : AppColors.inputBorder;
  Color get errorColor => dark ? AppColors.lightError : AppColors.danger;
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color, width: width),
  );
  Widget field(String key, String label, {bool optional = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: TextFormField(
      key: ValueKey(key),
      initialValue: data[key],
      onChanged: (value) => data[key] = value,
      cursorColor: textColor,
      style: GoogleFonts.poppins(color: textColor, fontSize: 14),
      decoration: InputDecoration(
        hintText: label,
        filled: true,
        errorMaxLines: 2,
        errorStyle: GoogleFonts.poppins(color: errorColor),
        hintStyle: GoogleFonts.poppins(color: textColor, fontSize: 14),
        fillColor: fieldColor,
        enabledBorder: border(borderColor),
        errorBorder: border(errorColor),
        focusedBorder: border(AppColors.primary, 2),
        isDense: true,
        contentPadding: const EdgeInsets.all(12),
      ),
      keyboardType: key == 'price'
          ? const TextInputType.numberWithOptions(decimal: true)
          : key == 'phone'
          ? TextInputType.phone
          : TextInputType.text,
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return optional ? null : 'Kiriting';
        if (key == 'price') {
          final price = num.tryParse(text.replaceAll(',', '.'));
          if (price == null || !price.isFinite || price <= 0) {
            return 'Narx xato';
          }
        }
        if (key == 'phone' &&
            !RegExp(r'^\+?\d{7,15}$').hasMatch(text.replaceAll(RegExp(r'[\s()-]'), ''))) {
          return 'Telefon raqamini tekshiring';
        }
        return null;
      },
    ),
  );
  String date(DateTime day) => day.toIso8601String().split('T').first;
  Future<void> submit() async {
    if (!form.currentState!.validate() || dates == null) {
      if (dates == null) {
        notice(
          isFlight ? 'Jo‘nash sanasini tanlang' : 'Tur sanalarini tanlang',
          ToastificationType.info,
          Icons.info_outline,
        );
      }
      scroll.animateTo(0, duration: const Duration(milliseconds: 230), curve: Curves.easeOut);
      return;
    }
    data.updateAll((key, value) => value.trim());
    FocusScope.of(context).unfocus();
    final range = dates!;
    final fields = <String, dynamic>{
      ...data,
      'id': '',
      'kind': kind,
      'title': isFlight
          ? '${data['origin']} → ${data['destination']}'
          : '${data['destination']} – $days kun',
      'currency': 'USD',
      'price': data['price']!.replaceAll(',', '.'),
      'start': date(range.start),
      'end': isFlight ? '' : date(range.end),
      'map': Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': data['destination']!,
      }).toString(),
    };
    final home = context.read<HomeCubit>();
    await context.read<ImageCubit>().uploadTrip(
      (url) => home.addTrip(Trip.fromJson({...fields, 'image': url})),
    );
  }
  Future<void> close() async {
    final state = context.read<ImageCubit>().state;
    if (state.busy) return;
    final dirty =
        data.values.any((v) => v.trim().isNotEmpty) ||
        dates != null ||
        state.draft != null ||
        kind != 'flight';
    if (dirty) {
      final leave = await showCupertinoDialog<bool>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Saqlamasdan chiqasizmi?'),
          content: const Text('Kiritilgan ma’lumotlar yo‘qoladi.'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Qolish'),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Chiqish'),
            ),
          ],
        ),
      );
      if (leave != true) return;
    }
    if (mounted) Navigator.pop(context);
  }
  void notice(String message, ToastificationType type, IconData icon) {
    toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.flat,
      title: Text(message),
      backgroundColor: dark ? AppColors.panel : AppColors.white,
      foregroundColor: textColor,
      icon: Icon(icon, size: 25, color: textColor),
      autoCloseDuration: const Duration(seconds: 4),
      alignment: Alignment.topCenter,
      showProgressBar: false,
      borderRadius: BorderRadius.circular(18),
    );
  }
  @override
  Widget build(BuildContext context) => BlocConsumer<ImageCubit, ImageState>(
    listener: (context, state) {
      if (!state.saved && state.error == null) return;
      notice(
        state.error ?? 'Sayohat qo‘shildi',
        state.saved ? ToastificationType.success : ToastificationType.error,
        state.saved ? Icons.check_circle_outline : Icons.error_outline,
      );
      if (state.saved) Navigator.pop(context);
    },
    builder: (context, state) => PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, result) {
        if (!popped) close();
      },
      child: Padding(
        padding: MediaQuery.viewInsetsOf(context),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Yangi sayohat',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: state.busy ? null : close,
                      icon: Icon(Icons.close, semanticLabel: 'Yopish', size: 20, color: textColor),
                    ),
                  ],
                ),
                Flexible(
                  child: AbsorbPointer(
                    absorbing: state.saving,
                    child: SingleChildScrollView(
                      controller: scroll,
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Form(
                        key: form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<String>(
                              showSelectedIcon: false,
                              style: SegmentedButton.styleFrom(
                                backgroundColor: fieldColor,
                                foregroundColor: textColor,
                                selectedBackgroundColor: AppColors.primary,
                                selectedForegroundColor: AppColors.white,
                                side: BorderSide(color: borderColor),
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              segments: const [
                                ButtonSegment(value: 'flight', label: Text('Aviachipta')),
                                ButtonSegment(value: 'tour', label: Text('Tur paketi')),
                              ],
                              selected: {kind},
                              onSelectionChanged: (s) {
                                if (s.single == kind) return;
                                setState(() {
                                  kind = s.single;
                                  dates = null;
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 8,
                              children: [
                                Expanded(child: field('origin', 'Qayerdan')),
                                Expanded(child: field('destination', 'Qayerga')),
                              ],
                            ),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(64, 48),
                                side: BorderSide(color: borderColor),
                                foregroundColor: textColor,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                backgroundColor: fieldColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: pickDates,
                              child: Text(dateLabel, textAlign: TextAlign.center),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 8,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: field('provider', isFlight ? 'Aviakompaniya' : 'Turfirma'),
                                ),
                                Expanded(flex: 2, child: field('price', 'Narx (USD)')),
                              ],
                            ),
                            field('phone', 'Telefon', optional: true),
                            PickImageWidget(state: state),
                            const SizedBox(height: 8),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                disabledBackgroundColor: AppColors.primary,
                                minimumSize: const Size(64, 48),
                                foregroundColor: AppColors.white,
                                side: const BorderSide(color: AppColors.primary),
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: state.busy ? null : submit,
                              child: state.saving
                                  ? const SizedBox.square(
                                      dimension: 26,
                                      child: CircularProgressIndicator(
                                        color: AppColors.white,
                                        strokeWidth: 2.5,
                                        semanticsLabel: 'Qo‘shilmoqda',
                                      ),
                                    )
                                  : const Icon(
                                      Icons.check_rounded,
                                      color: AppColors.white,
                                      size: 26,
                                      semanticLabel: 'Qo‘shish',
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
