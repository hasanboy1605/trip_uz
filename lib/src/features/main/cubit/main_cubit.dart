import 'package:flutter_bloc/flutter_bloc.dart';
part 'main_state.dart';
class MainCubit extends Cubit<MainState> {
  MainCubit() : super(const MainState());
  void changePage(int index) => emit(MainState(currentIndex: index));
}
