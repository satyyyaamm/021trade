import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/core/widgets/pill_button.dart';
import 'package:o21trade/core/widgets/stock_row.dart';
import 'package:o21trade/features/market/application/market_feed.dart';
import 'package:o21trade/features/market/domain/stock_catalog.dart';
import 'package:o21trade/routing/routes.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final pace = ref.watch(tickPaceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.pagePadding,
            tokens.pagePadding,
            tokens.pagePadding,
            tokens.cardGap,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Market', style: Theme.of(context).textTheme.headlineSmall),
              SizedBox(height: tokens.cardGap),
              Wrap(
                spacing: tokens.cardGap,
                runSpacing: tokens.cardGap,
                children: [
                  PillButton(
                    label: 'Normal',
                    selected: pace == TickPace.normal,
                    onPressed: () => ref
                        .read(tickPaceProvider.notifier)
                        .setPace(TickPace.normal),
                  ),
                  PillButton(
                    label: 'Fast',
                    selected: pace == TickPace.fast,
                    onPressed: () => ref
                        .read(tickPaceProvider.notifier)
                        .setPace(TickPace.fast),
                  ),
                  PillButton(
                    label: 'Stress',
                    selected: pace == TickPace.stress,
                    onPressed: () => ref
                        .read(tickPaceProvider.notifier)
                        .setPace(TickPace.stress),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(
              tokens.pagePadding,
              0,
              tokens.pagePadding,
              tokens.pagePadding + MediaQuery.paddingOf(context).bottom,
            ),
            itemCount: StockCatalog.symbols.length,
            separatorBuilder: (context, index) =>
                SizedBox(height: tokens.cardGap),
            itemBuilder: (context, index) {
              final symbol = StockCatalog.symbols[index];
              return StockRow(
                key: ValueKey(symbol),
                symbol: symbol,
                index: index,
                onTap: () => context.push(Routes.trade(symbol)),
              );
            },
          ),
        ),
      ],
    );
  }
}
