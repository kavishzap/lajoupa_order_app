import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/config_error_app.dart';
import 'core/config/env.dart';
import 'core/router/app_router.dart';
import 'core/session/app_session.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/data/mpin_service.dart';
import 'features/menu/data/repositories/menu_repository.dart';
import 'features/menu/presentation/bloc/cart_cubit.dart';
import 'features/company/data/company_service.dart';
import 'features/order/data/repositories/order_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Env.load();

  if (!Env.isConfigured) {
    runApp(const ConfigErrorApp());
    return;
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );

  final companyService = CompanyService();
  final authService = AuthService(companyService: companyService);
  final mpinService = MpinService();
  final appSession = AppSession();
  final menuRepository = MenuRepository();
  final orderRepository = OrderRepository();
  final cartCubit = CartCubit();
  final appRouter = AppRouter(
    authService: authService,
    mpinService: mpinService,
    appSession: appSession,
    orderRepository: orderRepository,
  );

  runApp(
    LajoupaApp(
      authService: authService,
      mpinService: mpinService,
      appSession: appSession,
      appRouter: appRouter,
      menuRepository: menuRepository,
      orderRepository: orderRepository,
      cartCubit: cartCubit,
      companyService: companyService,
    ),
  );
}
