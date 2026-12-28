import '../entities/home.dart';

abstract class HomeRepository {
  Future<HomeOverview> getOverview();
}
