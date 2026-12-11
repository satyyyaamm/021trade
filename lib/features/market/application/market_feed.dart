import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:o21trade/features/market/domain/quote.dart';
import 'package:o21trade/features/market/domain/stock_catalog.dart';

enum TickPace { normal, fast, stress }

extension TickPaceRate on TickPace {
  int get perStockPerSecond => switch (this) {
    TickPace.normal => 1,
    TickPace.fast => 3,
    TickPace.stress => 8,
  };
}

class TickPaceController extends Notifier<TickPace> {
  @override
  TickPace build() => TickPace.normal;

  void setPace(TickPace pace) => state = pace;
}

final tickPaceProvider = NotifierProvider<TickPaceController, TickPace>(
  TickPaceController.new,
);

class MarketFeed extends Notifier<MarketState> {
  Timer? _timer;
  var _cursor = 0;
  final _random = Random();

  @override
  MarketState build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(tickPaceProvider, (_, _) => _restart());
    _restart();
    return MarketState.initial();
  }

  void _restart() {
    _timer?.cancel();
    final perSecond =
        ref.read(tickPaceProvider).perStockPerSecond *
        StockCatalog.symbols.length;
    final interval = Duration(microseconds: (1000000 / perSecond).round());
    _timer = Timer.periodic(interval, (_) => _tick());
  }

  void _tick() {
    final symbols = StockCatalog.symbols;
    final symbol = symbols[_cursor % symbols.length];
    _cursor++;
    final current = state.quotes[symbol];
    if (current == null) return;
    final steps = _random.nextInt(5) - 2;
    if (steps == 0) return;
    state = state.replace(current.moveTo(stepPrice(current.ltp, steps)));
  }
}

final marketFeedProvider = NotifierProvider<MarketFeed, MarketState>(
  MarketFeed.new,
);
