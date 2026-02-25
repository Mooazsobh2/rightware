import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/entities/shop.dart';
import '../../domain/usecases/get_shops.dart';
import 'shops_state.dart';

class ShopsCubit extends Cubit<ShopsState> {
  final GetShops _getShops;
  final AppConfig _config;

  Timer? _debounce;

  ShopsCubit({required GetShops getShops, required AppConfig config})
      : _getShops = getShops,
        _config = config,
        super(const ShopsState());

  Future<void> load() async {
    if (_config.secretKey.trim().isEmpty) {
      emit(
        state.copyWith(
          status: ShopsStatus.failure,
          errorMessage:
              'Missing SECRET_KEY. Run with --dart-define=SECRET_KEY=... (or --dart-define-from-file).',
        ),
      );
      return;
    }

    emit(state.copyWith(status: ShopsStatus.loading, errorMessage: null));
    try {
      final shops = await _getShops(deviceKind: _config.deviceKind);
      emit(
        state.copyWith(
          status: ShopsStatus.success,
          allShops: shops,
          visibleShops: _apply(
            all: shops,
            query: state.query,
            openOnly: state.openOnly,
            sort: state.sort,
          ),
        ),
      );
    } on AppException catch (e) {
      emit(state.copyWith(status: ShopsStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          status: ShopsStatus.failure,
          errorMessage: 'Unexpected error. Please try again.',
        ),
      );
    }
  }

  void onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final nextQuery = value;
      emit(
        state.copyWith(
          query: nextQuery,
          visibleShops: _apply(
            all: state.allShops,
            query: nextQuery,
            openOnly: state.openOnly,
            sort: state.sort,
          ),
        ),
      );
    });
  }

  void clearQuery() {
    _debounce?.cancel();
    emit(
      state.copyWith(
        query: '',
        visibleShops: _apply(
          all: state.allShops,
          query: '',
          openOnly: state.openOnly,
          sort: state.sort,
        ),
      ),
    );
  }

  void toggleOpenOnly(bool value) {
    emit(
      state.copyWith(
        openOnly: value,
        visibleShops: _apply(
          all: state.allShops,
          query: state.query,
          openOnly: value,
          sort: state.sort,
        ),
      ),
    );
  }

  void changeSort(ShopsSort sort) {
    emit(
      state.copyWith(
        sort: sort,
        visibleShops: _apply(
          all: state.allShops,
          query: state.query,
          openOnly: state.openOnly,
          sort: sort,
        ),
      ),
    );
  }

  void clearAll() {
    _debounce?.cancel();
    emit(
      state.copyWith(
        query: '',
        openOnly: false,
        sort: ShopsSort.etaAsc,
        visibleShops: _apply(
          all: state.allShops,
          query: '',
          openOnly: false,
          sort: ShopsSort.etaAsc,
        ),
      ),
    );
  }

  List<Shop> _apply({
    required List<Shop> all,
    required String query,
    required bool openOnly,
    required ShopsSort sort,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    Iterable<Shop> filtered = all;
    if (openOnly) {
      filtered = filtered.where((s) => s.availability);
    }

    if (normalizedQuery.isNotEmpty) {
      filtered = filtered.where((s) {
        final name = '${s.nameEn} ${s.nameAr}'.toLowerCase();
        final desc = '${s.descriptionEn} ${s.descriptionAr}'.toLowerCase();
        return name.contains(normalizedQuery) || desc.contains(normalizedQuery);
      });
    }

    final list = filtered.toList(growable: false);
    list.sort((a, b) {
      switch (sort) {
        case ShopsSort.etaAsc:
          final am = a.estimatedDeliveryTimeMinutes ?? 1 << 30;
          final bm = b.estimatedDeliveryTimeMinutes ?? 1 << 30;
          return am.compareTo(bm);
        case ShopsSort.minimumOrderAsc:
          return a.minimumOrderAmount.compareTo(b.minimumOrderAmount);
      }
    });

    return list;
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
