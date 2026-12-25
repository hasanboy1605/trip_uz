import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:trip_uz/src/core/consts/theme/app_theme.dart';
import 'package:trip_uz/src/core/router/app_router.dart';
import 'package:trip_uz/src/core/utils/hive_service.dart';
import 'package:trip_uz/src/features/detail/cubit/detail_cubit.dart';
import 'package:trip_uz/src/features/favorite/cubit/like_cubit.dart';
import 'package:trip_uz/src/features/home/cubit/home_cubit.dart';
class App extends StatelessWidget {
  const App({super.key});
  static ThemeData _poppins(ThemeData theme) =>
      theme.copyWith(textTheme: GoogleFonts.poppinsTextTheme(theme.textTheme));
  static final _light = _poppins(TravelTheme.light);
  static final _dark = _poppins(TravelTheme.dark);
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => HomeCubit()..getData()),
      BlocProvider(create: (_) => DetailCubit()),
      BlocProvider(create: (_) => LikeCubit(HiveService.box)),
    ],
    child: ValueListenableBuilder(
      valueListenable: HiveService.box.listenable(keys: const ['darkMode']),
      builder: (context, box, _) {
        final dark = box.get('darkMode', defaultValue: true) == true;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Trip_uz',
          theme: _light,
          darkTheme: _dark,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          initialRoute: AppRouter.main,
          onGenerateRoute: AppRouter.onGenerateRoute,
        );
      },
    ),
  );
}
