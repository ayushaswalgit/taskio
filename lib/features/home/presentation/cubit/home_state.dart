part of 'home_cubit.dart';
enum HomeStatus {
  initial,
  loading,
  loaded,
  error,
}

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.dashboard,
    this.errorMessage = '',
    this.isRefreshing =false
  });

  final HomeStatus status;

  final HomeDashboardEntity? dashboard;

  final String errorMessage;
  final bool isRefreshing;
  bool get isLoading => status == HomeStatus.loading;

  HomeState copyWith({
    HomeStatus? status,
    HomeDashboardEntity? dashboard,
    String? errorMessage,
    bool ? isRefreshing,
  }) {
    return HomeState(
      status: status ?? this.status,
      dashboard: dashboard ?? this.dashboard,
      errorMessage: errorMessage ?? this.errorMessage,
      isRefreshing:  isRefreshing ?? this.isRefreshing
    );
  }

  @override
  List<Object?> get props => [
    status,
    dashboard,
    errorMessage,
    isRefreshing,
  ];
}