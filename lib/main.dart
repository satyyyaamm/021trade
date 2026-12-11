import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:o21trade/app.dart';
import 'package:o21trade/features/portfolio/application/portfolio_controller.dart';
import 'package:o21trade/storage/portfolio_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  final store = PortfolioStore();
  final portfolio = await store.load();
  runApp(
    ProviderScope(
      overrides: [
        portfolioStoreProvider.overrideWithValue(store),
        initialPortfolioProvider.overrideWithValue(portfolio),
      ],
      child: const TradeApp(),
    ),
  );
}
