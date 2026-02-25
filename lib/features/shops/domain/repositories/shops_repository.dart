import '../entities/shop.dart';

abstract interface class ShopsRepository {
  Future<List<Shop>> getAllShops({required String deviceKind});
}

