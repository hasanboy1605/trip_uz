import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trip_uz/src/core/consts/colors/app_colors.dart';
import 'package:trip_uz/src/core/utils/write_client.dart';
import 'package:trip_uz/src/core/widgets/show_no_internet_sheet.dart';
import 'package:trip_uz/src/features/home/cubit/home_cubit.dart';
import 'package:trip_uz/src/features/home/widgets/add_trip_widget.dart';
import 'package:trip_uz/src/features/home/widgets/category_widget.dart';
import 'package:trip_uz/src/features/home/widgets/input_widget.dart';
import 'package:trip_uz/src/features/home/widgets/sayohat_list_widget.dart';
import 'package:trip_uz/src/features/home/widgets/search_widget.dart';
import 'package:trip_uz/src/features/profile/cubit/image_cubit.dart';
import 'package:trip_uz/src/features/profile/repository/image_repository.dart';
class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key, this.active = true});
  final bool active;
  @override
  State<TripsScreen> createState() => _TripsScreenState();
}
class _TripsScreenState extends State<TripsScreen> {
  StreamSubscription<List<ConnectivityResult>>? subscription;
  bool offline = false;
  bool sheetOpen = false;
  @override
  void initState() {
    super.initState();
    _watchNetwork();
  }
  Future<void> _watchNetwork() async {
    final network = Connectivity();
    try {
      final initial = await network.checkConnectivity();
      if (!mounted) return;
      _connection(initial);
      subscription = network.onConnectivityChanged.listen(_connection, onError: (Object _) {});
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
  void _connection(List<ConnectivityResult> connections) {
    if (!mounted) return;
    final wasOffline = offline;
    offline = connections.contains(ConnectivityResult.none);
    final cubit = context.read<HomeCubit>();
    final state = cubit.state;
    if (offline) {
      if (!wasOffline) _showSheet();
    } else if (wasOffline || state is HomeErrorState && state.networkError) {
      cubit.getData();
    }
  }
  @override
  void didUpdateWidget(TripsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && offline) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showSheet());
    }
  }
  Future<void> _showSheet() async {
    if (!mounted || sheetOpen || !widget.active || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    sheetOpen = true;
    try {
      await showNoInternetSheet(context, context.read<HomeCubit>(), offline: offline);
    } finally {
      sheetOpen = false;
    }
  }
  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => BlocConsumer<HomeCubit, HomeState>(
    listenWhen: (previous, current) =>
        previous is HomeLoadingState && current is HomeErrorState && current.networkError,
    listener: (_, _) => _showSheet(),
    builder: (context, state) {
      final cubit = context.read<HomeCubit>();
      final panel = Theme.brightnessOf(context) == Brightness.dark
          ? AppColors.panel
          : AppColors.white;
      return Scaffold(
        backgroundColor: Theme.brightnessOf(context) == Brightness.dark
            ? AppColors.canvas
            : AppColors.lightCanvas,
        resizeToAvoidBottomInset: false,
        floatingActionButton: state is HomeSuccessState
            ? FloatingActionButton.extended(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                elevation: 5,
                icon: const Icon(LucideIcons.plus, size: 22),
                label: Text(
                  'Qo‘shish',
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  backgroundColor: panel,
                  isScrollControlled: true,
                  useSafeArea: true,
                  showDragHandle: false,
                  isDismissible: false,
                  enableDrag: false,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  constraints: const BoxConstraints(maxWidth: 620),
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider.value(value: cubit),
                      BlocProvider(
                        create: (_) => ImageCubit.trip(
                          repository: context.read<ImageRepository?>(),
                          client: context.read<WriteClient?>(),
                        ),
                      ),
                    ],
                    child: const AddTripWidget(),
                  ),
                ),
              )
            : null,
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: cubit.getData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              const SearchWidget(),
              const SizedBox(height: 22),
              const InputWidget(),
              const SizedBox(height: 14),
              CategoryWidget(selected: state.filter, onSelected: cubit.filter),
              const SizedBox(height: 24),
              SayohatListWidget(state: state, onRetry: cubit.getData),
              const SizedBox(height: 76),
            ],
          ),
        ),
      );
    },
  );
}
