import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/features/profile/cubit/image_cubit.dart';
import 'package:trip_uz/src/features/profile/widgets/image_widget.dart';
class EditProfileWidget extends StatefulWidget {
  const EditProfileWidget({super.key, required this.name});
  final String name;
  static Future<void> show(BuildContext context, String name) async {
    final cubit = context.read<ImageCubit>();
    cubit.reset();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: EditProfileWidget(name: name),
      ),
    );
    cubit.reset();
  }
  @override
  State<EditProfileWidget> createState() => _EditProfileWidgetState();
}
class _EditProfileWidgetState extends State<EditProfileWidget> {
  final form = GlobalKey<FormState>();
  late String name = widget.name;
  Future<void> pick() async {
    FocusScope.of(context).unfocus();
    final gallery = await ImageWidget.choose(context);
    if (gallery != null && mounted) await context.read<ImageCubit>().pick(gallery);
  }
  void save() {
    if (!form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<ImageCubit>().save(name);
  }
  @override
  Widget build(BuildContext context) {
    final dark = Theme.brightnessOf(context) == Brightness.dark;
    final panel = dark ? AppColors.panel : AppColors.white;
    final field = dark ? AppColors.field : AppColors.input;
    final color = dark ? AppColors.white : AppColors.black;
    return BlocConsumer<ImageCubit, ImageState>(
      listenWhen: (_, state) => state.saved,
      listener: (context, _) => Navigator.pop(context),
      builder: (context, state) {
        final photo = state.draft ?? state.photo;
        final close = state.busy ? null : () => Navigator.pop(context);
        return PopScope(
          canPop: !state.busy,
          child: AlertDialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
            backgroundColor: panel,
            scrollable: true,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
            titlePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    'Profilni tahrirlash',
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  onPressed: close,
                  icon: const Icon(Icons.close_rounded, semanticLabel: 'Yopish'),
                ),
              ],
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            content: SizedBox(
              width: 340,
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: state.busy ? null : pick,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              CircleAvatar(
                                radius: 48,
                                backgroundColor: field,
                                backgroundImage: photo == null ? null : MemoryImage(photo),
                                child: photo == null
                                    ? const Icon(
                                        Icons.person_rounded,
                                        size: 64,
                                        color: AppColors.primary,
                                      )
                                    : null,
                              ),
                              CircleAvatar(
                                radius: 19,
                                backgroundColor: panel,
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: AppColors.primary,
                                  child: state.picking
                                      ? const SizedBox.square(
                                          dimension: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.camera_alt_rounded,
                                          size: 18,
                                          color: AppColors.white,
                                        ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            photo == null ? 'Rasm qo‘yish' : 'Rasmni almashtirish',
                            style: GoogleFonts.poppins(
                              color: dark ? AppColors.white : AppColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      initialValue: widget.name,
                      enabled: !state.busy,
                      maxLength: 30,
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                      style: GoogleFonts.poppins(fontSize: 16),
                      cursorColor: AppColors.primary,
                      decoration: InputDecoration(
                        labelText: 'Ismingiz',
                        filled: true,
                        fillColor: field,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) => name = value,
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? 'Ismingizni kiriting' : null,
                    ),
                    if (state.error != null)
                      Text(
                        state.error!,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: dark ? AppColors.lightError : AppColors.danger,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actionsPadding: const EdgeInsets.all(18),
            actions: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: color,
                  minimumSize: const Size(96, 48),
                ),
                onPressed: close,
                child: Text('Bekor', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: AppColors.primary,
                  minimumSize: const Size(112, 48),
                ),
                onPressed: state.busy ? null : save,
                child: state.saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                      )
                    : Text('Saqlash', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
      },
    );
  }
}
