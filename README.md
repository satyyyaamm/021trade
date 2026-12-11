# 021trade

A local stock watchlist and paper-trading app for ten NSE symbols. Prices come from an in-app mock feed. Nothing is loaded from a network.

## Run

```bash
flutter pub get
flutter run
```

The app starts with ₹10,00,000 of fake cash and no watchlists. Use Normal, Fast, or Stress on the Market tab to change how quickly prices tick.

## What's included

- Watchlists: create, rename, delete, add, remove, and drag to reorder. They are restored after a restart.
- Live prices for RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, and AXISBANK.
- Buy and sell at the last price when you submit. A buy spends cash. A sell adds the sale value back to cash and reduces the shares you hold.
- Holdings with live profit and loss, sorting, and an orders list.

Cash, watchlists, holdings, and orders are stored on the device. Prices start again from fixed values each time the app launches.
