// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rightware_test/core/config/app_config.dart';
import 'package:rightware_test/features/shops/domain/repositories/shops_repository.dart';
import 'package:rightware_test/features/shops/domain/usecases/get_shops.dart';
import 'package:rightware_test/features/shops/domain/entities/shop.dart';
import 'package:rightware_test/features/shops/presentation/cubit/shops_cubit.dart';
import 'package:rightware_test/features/shops/presentation/pages/shops_page.dart';

void main() {
  testWidgets('Shows shops screen title', (WidgetTester tester) async {
    final cubit = ShopsCubit(
      getShops: GetShops(_FakeShopsRepository()),
      config: const AppConfig(
        baseUrl: 'https://api.orianosy.com',
        deviceKind: 'mobile',
        secretKey: 'test',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const ShopsPage(),
        ),
      ),
    );

    expect(find.text('Grocery Shops'), findsOneWidget);

    await cubit.close();
  });
}

class _FakeShopsRepository implements ShopsRepository {
  @override
  Future<List<Shop>> getAllShops({required String deviceKind}) async => const [];
}
