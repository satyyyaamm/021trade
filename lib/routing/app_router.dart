import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:o21trade/features/market/presentation/market_screen.dart';
import 'package:o21trade/features/portfolio/presentation/confirmation_screen.dart';
import 'package:o21trade/features/portfolio/presentation/holdings_screen.dart';
import 'package:o21trade/features/portfolio/presentation/orders_screen.dart';
import 'package:o21trade/features/portfolio/presentation/ticket_screen.dart';
import 'package:o21trade/features/shell/presentation/home_shell.dart';
import 'package:o21trade/features/watchlist/presentation/watchlist_screen.dart';
import 'package:o21trade/routing/routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.watchlist,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.watchlist,
                builder: (context, state) => const WatchlistScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.market,
                builder: (context, state) => const MarketScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.holdings,
                builder: (context, state) => const HoldingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.orders,
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/trade/:symbol',
        builder: (context, state) {
          return TicketScreen(symbol: state.pathParameters['symbol'] ?? '');
        },
        routes: [
          GoRoute(
            path: 'confirmation/:orderId',
            builder: (context, state) {
              return ConfirmationScreen(
                symbol: state.pathParameters['symbol'] ?? '',
                orderId: state.pathParameters['orderId'] ?? '',
              );
            },
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
