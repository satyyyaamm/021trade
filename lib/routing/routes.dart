abstract final class Routes {
  static const watchlist = '/watchlist';
  static const market = '/market';
  static const holdings = '/holdings';
  static const orders = '/orders';

  static String trade(String symbol) => '/trade/$symbol';

  static String confirmation(String symbol, String orderId) {
    return '/trade/$symbol/confirmation/$orderId';
  }
}
