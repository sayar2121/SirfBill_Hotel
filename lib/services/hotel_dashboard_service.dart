import '../models/hotel_dashboard_model.dart';
import '../config/api_client.dart';

class HotelDashboardService {
  static Future<HotelDashboardOverviewData> fetchOverview() async {
    final res = await ApiClient().dio.get('/api/hotel/dashboard/overview');
    if (res.data is Map<String, dynamic>) {
      return HotelDashboardOverviewData.fromJson(res.data as Map<String, dynamic>);
    }
    return const HotelDashboardOverviewData();
  }
}
