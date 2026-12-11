import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/features/market/application/market_feed.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  /// Same height as the learning-app dock. Short enough for an icon and a label.
  static const _barHeight = 52.0;

  @override
  void initState() {
    super.initState();
    ref.read(marketFeedProvider);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final label = TextStyle(
      fontFamily: 'Inter',
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: tokens.textSecondary,
    );
    return Scaffold(
      extendBody: true,
      body: SafeArea(bottom: false, child: widget.shell),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.pagePadding,
          0,
          tokens.pagePadding,
          bottom > 0 ? bottom : tokens.cardGap,
        ),
        child: GlassTheme(
          data: const GlassThemeData.ios27(),
          child: GlassTabBar.bottom(
            selectedIndex: widget.shell.currentIndex,
            onTabSelected: (index) {
              widget.shell.goBranch(
                index,
                initialLocation: index == widget.shell.currentIndex,
              );
            },
            horizontalPadding: 0,
            verticalPadding: 0,
            spacing: tokens.cardGap / 2,
            barHeight: _barHeight,
            barBorderRadius: tokens.heroRadius,
            iconSize: 20,
            labelFontSize: 11,
            iconLabelSpacing: 2,
            indicatorColor: tokens.lime,
            indicatorSettings: LiquidGlassSettings.ios27Indicator.copyWith(
              glassColor: tokens.lime.withValues(alpha: 0.92),
            ),
            interactionGlowColor: tokens.lime,
            selectedIconColor: tokens.buttonLabel,
            unselectedIconColor: tokens.textSecondary,
            selectedLabelColor: tokens.buttonLabel,
            unselectedLabelColor: tokens.textSecondary,
            textStyle: label,
            selectedLabelStyle: label.copyWith(
              fontWeight: FontWeight.w600,
              color: tokens.buttonLabel,
            ),
            unselectedLabelStyle: label,
            tabs: const [
              GlassTab(
                icon: Icon(Icons.star_border, key: Key('nav-watchlist')),
                activeIcon: Icon(Icons.star),
                label: 'Watchlist',
              ),
              GlassTab(
                icon: Icon(Icons.show_chart, key: Key('nav-market')),
                label: 'Market',
              ),
              GlassTab(
                icon: Icon(Icons.pie_chart_outline, key: Key('nav-holdings')),
                activeIcon: Icon(Icons.pie_chart),
                label: 'Holdings',
              ),
              GlassTab(
                icon: Icon(Icons.receipt_long_outlined, key: Key('nav-orders')),
                activeIcon: Icon(Icons.receipt_long),
                label: 'Orders',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
