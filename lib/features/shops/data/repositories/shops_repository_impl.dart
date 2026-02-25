import '../../domain/entities/shop.dart';
import '../../domain/repositories/shops_repository.dart';
import '../datasources/shops_remote_data_source.dart';

class ShopsRepositoryImpl implements ShopsRepository {
  final ShopsRemoteDataSource _remote;

  const ShopsRepositoryImpl({required ShopsRemoteDataSource remote})
      : _remote = remote;

  @override
  Future<List<Shop>> getAllShops({required String deviceKind}) async {
    final dtos = await _remote.getAllShops(deviceKind: deviceKind);
    return dtos.map((e) => e.toEntity()).toList(growable: false);
  }
}

