import 'package:equatable/equatable.dart';

class Shop extends Equatable {
  final String id;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;
  final int minimumOrderAmount;
  final String minimumOrderCurrency;
  final String estimatedDeliveryTimeRaw;
  final int? estimatedDeliveryTimeMinutes;
  final String city;
  final String state;
  final String street;
  final String coverPhotoUrl;
  final String profilePhotoUrl;
  final bool availability;

  const Shop({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.minimumOrderAmount,
    required this.minimumOrderCurrency,
    required this.estimatedDeliveryTimeRaw,
    required this.estimatedDeliveryTimeMinutes,
    required this.city,
    required this.state,
    required this.street,
    required this.coverPhotoUrl,
    required this.profilePhotoUrl,
    required this.availability,
  });

  String get displayName => nameEn.isNotEmpty ? nameEn : nameAr;

  String get displayDescription =>
      descriptionEn.isNotEmpty ? descriptionEn : descriptionAr;

  String get locationLine {
    final parts = <String>[city, state, street].where((e) => e.trim().isNotEmpty);
    return parts.isEmpty ? 'Unknown' : parts.join(' · ');
  }

  @override
  List<Object?> get props => [
        id,
        nameEn,
        nameAr,
        descriptionEn,
        descriptionAr,
        minimumOrderAmount,
        minimumOrderCurrency,
        estimatedDeliveryTimeRaw,
        estimatedDeliveryTimeMinutes,
        city,
        state,
        street,
        coverPhotoUrl,
        profilePhotoUrl,
        availability,
      ];
}

