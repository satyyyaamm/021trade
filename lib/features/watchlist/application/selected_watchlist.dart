import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:o21trade/features/portfolio/application/portfolio_controller.dart';

class SelectedWatchlistController extends Notifier<String?> {
  @override
  String? build() {
    ref.listen(portfolioProvider, (_, next) {
      final id = state;
      final exists = id != null && next.watchlists.any((list) => list.id == id);
      if (exists) return;
      state = next.watchlists.isEmpty ? null : next.watchlists.first.id;
    });
    final lists = ref.read(portfolioProvider).watchlists;
    return lists.isEmpty ? null : lists.first.id;
  }

  void select(String id) => state = id;
}

final selectedWatchlistProvider =
    NotifierProvider<SelectedWatchlistController, String?>(
      SelectedWatchlistController.new,
    );
