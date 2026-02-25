import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../models/shop_dto.dart';

abstract interface class ShopsRemoteDataSource {
  Future<List<ShopDto>> getAllShops({required String deviceKind});
}

class ShopsRemoteDataSourceImpl implements ShopsRemoteDataSource {
  final Dio _dio;

  const ShopsRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<ShopDto>> getAllShops({required String deviceKind}) async {
    try {
      final response = await _dio.get(
        '/shop/test/find/all/shop',
        queryParameters: {'deviceKind': deviceKind},
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const AppException('Unexpected response format.');
      }

      final result = data['result'];
      if (result is! List) return const [];

      return result
          .whereType<Map>()
          .map((e) => ShopDto.fromJson(e.cast<String, dynamic>()))
          .toList(growable: false);
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }
}

