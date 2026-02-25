import '../entities/shop.dart';
import '../repositories/shops_repository.dart';

class GetShops {
  final ShopsRepository _repository;

  const GetShops(this._repository);

  Future<List<Shop>> call({required String deviceKind}) {
    return _repository.getAllShops(deviceKind: deviceKind);
  }
}

