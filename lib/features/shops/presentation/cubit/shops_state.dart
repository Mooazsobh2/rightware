import 'package:equatable/equatable.dart';

import '../../domain/entities/shop.dart';

enum ShopsStatus { initial, loading, success, failure }

enum ShopsSort { etaAsc, minimumOrderAsc }

class ShopsState extends Equatable {
  final ShopsStatus status;
  final String? errorMessage;

  final List<Shop> allShops;
  final List<Shop> visibleShops;

  final String query;
  final bool openOnly;
  final ShopsSort sort;

  const ShopsState({
    this.status = ShopsStatus.initial,
    this.errorMessage,
    this.allShops = const [],
    this.visibleShops = const [],
    this.query = '',
    this.openOnly = false,
    this.sort = ShopsSort.etaAsc,
  });

  ShopsState copyWith({
    ShopsStatus? status,
    String? errorMessage,
    List<Shop>? allShops,
    List<Shop>? visibleShops,
    String? query,
    bool? openOnly,
    ShopsSort? sort,
  }) {
    return ShopsState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      allShops: allShops ?? this.allShops,
      visibleShops: visibleShops ?? this.visibleShops,
      query: query ?? this.query,
      openOnly: openOnly ?? this.openOnly,
      sort: sort ?? this.sort,
    );
  }

  bool get hasActiveFilters => query.trim().isNotEmpty || openOnly;

  @override
  List<Object?> get props => [
        status,
        errorMessage,
        allShops,
        visibleShops,
        query,
        openOnly,
        sort,
      ];
}

