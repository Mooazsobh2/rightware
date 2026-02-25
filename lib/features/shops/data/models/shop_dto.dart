import '../../../../core/utils/eta_parser.dart';
import '../../domain/entities/shop.dart';

class LocalizedTextDto {
  final String en;
  final String ar;

  const LocalizedTextDto({required this.en, required this.ar});

  factory LocalizedTextDto.fromJson(Map<String, dynamic> json) {
    return LocalizedTextDto(
      en: (json['en'] as String?) ?? '',
      ar: (json['ar'] as String?) ?? '',
    );
  }
}

class MoneyDto {
  final int amount;
  final String currency;

  const MoneyDto({required this.amount, required this.currency});

  factory MoneyDto.fromJson(Map<String, dynamic> json) {
    final amount = json['amount'];
    return MoneyDto(
      amount: amount is int ? amount : int.tryParse('$amount') ?? 0,
      currency: (json['currency'] as String?) ?? '',
    );
  }
}

class AddressDto {
  final String city;
  final String state;
  final String street;

  const AddressDto({required this.city, required this.state, required this.street});

  factory AddressDto.fromJson(Map<String, dynamic> json) {
    return AddressDto(
      city: (json['city'] as String?) ?? '',
      state: (json['state'] as String?) ?? '',
      street: (json['street'] as String?) ?? '',
    );
  }
}

class ShopDto {
  final String id;
  final LocalizedTextDto shopName;
  final LocalizedTextDto description;
  final MoneyDto minimumOrder;
  final AddressDto address;
  final String estimatedDeliveryTime;
  final String profilePhoto;
  final String coverPhoto;
  final bool availability;

  const ShopDto({
    required this.id,
    required this.shopName,
    required this.description,
    required this.minimumOrder,
    required this.address,
    required this.estimatedDeliveryTime,
    required this.profilePhoto,
    required this.coverPhoto,
    required this.availability,
  });

  factory ShopDto.fromJson(Map<String, dynamic> json) {
    return ShopDto(
      id: (json['_id'] as String?) ?? '',
      shopName: LocalizedTextDto.fromJson(
        (json['shopName'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
      ),
      description: LocalizedTextDto.fromJson(
        (json['description'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
      ),
      minimumOrder: MoneyDto.fromJson(
        (json['minimumOrder'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
      ),
      address: AddressDto.fromJson(
        (json['address'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
      ),
      estimatedDeliveryTime: (json['estimatedDeliveryTime'] as String?) ?? '',
      profilePhoto: (json['profilePhoto'] as String?) ?? '',
      coverPhoto: (json['coverPhoto'] as String?) ?? '',
      availability: (json['availability'] as bool?) ?? false,
    );
  }

  Shop toEntity() {
    final raw = estimatedDeliveryTime;
    return Shop(
      id: id,
      nameEn: shopName.en,
      nameAr: shopName.ar,
      descriptionEn: description.en,
      descriptionAr: description.ar,
      minimumOrderAmount: minimumOrder.amount,
      minimumOrderCurrency: minimumOrder.currency,
      estimatedDeliveryTimeRaw: raw,
      estimatedDeliveryTimeMinutes: tryParseEtaMinutes(raw),
      city: address.city,
      state: address.state,
      street: address.street,
      coverPhotoUrl: coverPhoto,
      profilePhotoUrl: profilePhoto,
      availability: availability,
    );
  }
}
