import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hotel_dashboard_model.dart';
import '../services/hotel_dashboard_service.dart';

class HotelDashboardState {
  final bool isLoading;
  final HotelDashboardOverviewData data;
  final String? error;

  const HotelDashboardState({
    this.isLoading = false,
    this.data = const HotelDashboardOverviewData(),
    this.error,
  });

  HotelDashboardState copyWith({
    bool? isLoading,
    HotelDashboardOverviewData? data,
    String? error,
  }) {
    return HotelDashboardState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error,
    );
  }
}

class HotelDashboardNotifier extends Notifier<HotelDashboardState> {
  @override
  HotelDashboardState build() {
    Future.microtask(loadOverview);
    return const HotelDashboardState(isLoading: true);
  }

  Future<void> loadOverview() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final overview = await HotelDashboardService.fetchOverview();
      state = state.copyWith(isLoading: false, data: overview);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
