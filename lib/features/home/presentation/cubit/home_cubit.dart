import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../domain/entities/home_dashboard_entity.dart';
import '../../domain/usecases/load_home_dashboard_use_case.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required LoadHomeDashboardUseCase loadHomeDashboardUseCase,
  })  : _loadHomeDashboardUseCase = loadHomeDashboardUseCase,
        super(HomeState());
  final LoadHomeDashboardUseCase _loadHomeDashboardUseCase;


  Future<void> loadDashboard() async {
    try {
      emit(
        state.copyWith(
          status: HomeStatus.loading,
          errorMessage: '',
        ),
      );

      final dashboard = await _loadHomeDashboardUseCase();

      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          dashboard: dashboard,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }


  Future<void> refreshDashboard() async {
    try {
      emit(
        state.copyWith(
          isRefreshing: true,
          errorMessage: '',
        ),
      );

      final dashboard = await _loadHomeDashboardUseCase();

      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          dashboard: dashboard,
          isRefreshing: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isRefreshing: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
