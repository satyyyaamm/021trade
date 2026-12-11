# 021trade

A local stock watchlist and paper-trading app for ten NSE symbols. Prices come from one in-app mock feed. There is no backend, no network, and no API key.

The Dart package is named `o21trade` because a package name cannot start with a digit. The app title is still 021trade.

## Run

Flutter 3.44 or newer, with Dart 3.12.

```bash
flutter pub get
flutter run
```

On first launch the account has ₹10,00,000 of fake cash and no watchlists. Cash can be increased from the holdings screen. Prices start from the seeds below and are not restored after a restart.

```bash
flutter test
```

Tests cover order rules, storage, and the main screens. Do not use `pumpAndSettle` against this app: the price timer never goes idle.

## Using the app

Four tabs sit in a glass bar: Watchlist, Market, Holdings, and Orders.

**Watchlist.** Lists start empty. The Watchlist button creates one. The page title is the current list; the chevron switches lists, and the menu adds a stock, renames the list, or deletes it. A symbol appears once in a list and can appear in several lists. Rows can be removed or dragged to reorder. Tapping a row opens the trade ticket.

**Market.** All ten symbols, with Normal, Fast, and Stress tick speeds. Tapping a row opens the same ticket.

**Holdings.** Cash, invested value, and profit or loss, then one row per holding. Sort order refreshes about every 300ms, and only when the order of symbols actually changes.

**Orders.** Every accepted buy and sell, newest first. The price on an order is the price at submit, not the live quote.

**Trade.** Buy or sell a whole number of shares, from 1 to 100,000, at the last price when you tap the button. A filled order opens a confirmation screen. A buy that costs more than the cash is rejected. A sell of more shares than you hold is rejected.

## Prices

One timer walks the ten symbols in turn, so each stock ticks at the selected pace:

| Pace | Ticks per second, per stock |
| --- | --- |
| Normal | 1 |
| Fast | 3 |
| Stress | 8 |

Each tick moves the price by −2 to +2 steps of ₹0.05, and never below ₹1.00. A step of zero does not publish a new quote.

Change and change % are versus the price at launch. The green or red flash on a price is versus the previous tick.

| Symbol | Name | Launch price |
| --- | --- | --- |
| RELIANCE | Reliance Industries | ₹2,450.00 |
| TCS | Tata Consultancy Services | ₹4,150.00 |
| INFY | Infosys | ₹1,850.00 |
| HDFCBANK | HDFC Bank | ₹1,680.00 |
| ICICIBANK | ICICI Bank | ₹1,290.00 |
| SBIN | State Bank of India | ₹810.00 |
| ITC | ITC | ₹470.00 |
| LT | Larsen & Toubro | ₹3,550.00 |
| BHARTIARTL | Bharti Airtel | ₹1,620.00 |
| AXISBANK | Axis Bank | ₹1,080.00 |

## Buy and sell

Money is a `Decimal`, rounded to paise. A buy deducts quantity × last price and updates the weighted average. A sell adds quantity × last price back to cash, reduces the quantity, and leaves the average unchanged. Quantity 0 removes the holding.

The screen reads the last price, asks the portfolio rules for a new portfolio or an error, shows the new state immediately, then writes it to disk. If the write fails, the previous state is restored and the screen shows “Could not save. Try again.”

## What is saved

`shared_preferences` stores one JSON string under `o21trade.portfolio` (version 1): cash, watchlists, holdings, and orders. Quotes are not in that string. A missing or unreadable file loads a fresh portfolio.

## How the code is split

Screens do not own the rules. A screen calls a controller. The controller calls domain code that returns a new portfolio or an error. Domain files do not import Flutter, Riverpod, or GoRouter.

```
lib/
  main.dart                 load the saved portfolio, then start the app
  app.dart                  MaterialApp, watching only the router
  routing/                  GoRouter. The four tabs stay mounted.
  core/                     theme, money, formatting, shared widgets
  storage/                  read and write the portfolio JSON
  features/market/          catalog, quotes, and the mock feed
  features/watchlist/       watchlist model and which list is selected
  features/portfolio/       cash, holdings, orders, ticket, confirmation
  features/shell/           glass tab bar
```

Inside each feature, `domain/` is the rules, `application/` is the Riverpod controller, and `presentation/` is the screen.

A quote row watches only that symbol, so a tick rebuilds one row. The ticket quantity field does not rebuild on every tick. The holdings summary is a separate widget from the holdings list.

Shared widgets live in `lib/core/widgets/`: cards, stock rows, price text, buttons, the empty state, and the one-time entrance animation. Colors and spacing come from `lib/core/theme/app_theme.dart`.

## Packages

- [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) for state, without code generation
- [go_router](https://pub.dev/packages/go_router) for routes, written by hand
- [decimal](https://pub.dev/packages/decimal) for money
- [shared_preferences](https://pub.dev/packages/shared_preferences) for the saved portfolio
- [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets) for the tab bar
