import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/service_locator.dart';
import '../features/shops/presentation/cubit/shops_cubit.dart';
import '../features/shops/presentation/pages/shops_page.dart';
import 'theme/app_theme.dart';

class RightwareApp extends StatelessWidget {
  const RightwareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rightware Shops',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: BlocProvider(
        create: (_) => ShopsCubit(getShops: sl(), config: sl())..load(),
        child: const ShopsPage(),
      ),
    );
  }
}
