import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trip_uz/src/features/detail/repository/detail_repository.dart';
import 'package:url_launcher/url_launcher.dart';
part 'detail_state.dart';
class DetailCubit extends Cubit<DetailState> {
  DetailCubit() : super(DetailInitialState());
  static const supportPhone = String.fromEnvironment('SUPPORT_PHONE');
  Future<void> delete(String id) async {
    if (state is DetailLoadingState) return;
    emit(DetailLoadingState());
    try {
      await DetailRepository.delete(id);
      if (!isClosed) emit(DetailDeletedState());
    } on TimeoutException catch (e) {
      if (!isClosed) emit(DetailErrorState(e.message ?? 'Javob kechikdi.'));
    } on http.ClientException catch (e) {
      if (!isClosed) emit(DetailErrorState(e.message));
    } catch (_) {
      if (!isClosed) emit(DetailErrorState());
    }
  }
  Future<void> openUrl(String value) async {
    if (state is DetailLoadingState) return;
    try {
      final uri = Uri.parse(value);
      if (!['https', 'http', 'tel', 'mailto'].contains(uri.scheme) ||
          uri.path.isEmpty && uri.host.isEmpty ||
          !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError('Havola ochilmadi');
      }
    } catch (_) {
      if (!isClosed && state is! DetailLoadingState) emit(DetailLinkErrorState());
    }
  }
  Future<void> call(String phone) => openUrl('tel:${phone.replaceAll(RegExp(r'[\s()-]'), '')}');
}
