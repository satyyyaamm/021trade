import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/core/widgets/appear.dart';
import 'package:o21trade/core/widgets/empty_view.dart';
import 'package:o21trade/core/widgets/primary_button.dart';
import 'package:o21trade/core/widgets/stock_row.dart';
import 'package:o21trade/features/market/domain/stock_catalog.dart';
import 'package:o21trade/features/portfolio/application/portfolio_controller.dart';
import 'package:o21trade/features/watchlist/application/selected_watchlist.dart';
import 'package:o21trade/features/watchlist/domain/watchlist.dart';
import 'package:o21trade/routing/routes.dart';

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final lists = ref.watch(
      portfolioProvider.select((portfolio) => portfolio.watchlists),
    );
    final selectedId = ref.watch(selectedWatchlistProvider);
    Watchlist? selected;
    for (final list in lists) {
      if (list.id == selectedId) selected = list;
    }

    final aboveNav =
        MediaQuery.viewPaddingOf(context).bottom +
        tokens.buttonHeight +
        tokens.pagePadding;
    return Scaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: aboveNav),
        child: FloatingActionButton.extended(
          tooltip: 'New watchlist',
          onPressed: () => _create(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Watchlist'),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: tokens.pagePadding,
              bottom: tokens.cardGap,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (selected == null)
                    Padding(
                      padding: EdgeInsets.only(left: tokens.pagePadding),
                      child: Text(
                        'Watchlist',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    )
                  else ...[
                    SizedBox(width: tokens.pagePadding),
                    Flexible(
                      fit: FlexFit.loose,
                      child: Text(
                        selected.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.headlineSmall?.copyWith(height: 1),
                      ),
                    ),
                    Appear(
                      pop: true,
                      child: _WatchlistMenu(
                        tooltip: 'Switch watchlist',
                        icon: Icons.keyboard_arrow_down_rounded,
                        onSelected: (id) => ref
                            .read(selectedWatchlistProvider.notifier)
                            .select(id),
                        entries: [
                          for (final list in lists)
                            _MenuEntry(
                              value: list.id,
                              label: list.name,
                              color: list.id == selected.id
                                  ? tokens.lime
                                  : tokens.textPrimary,
                            ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: EdgeInsets.only(right: tokens.pagePadding),
                      child: Appear(
                        pop: true,
                        child: _WatchlistMenu(
                          tooltip: 'List actions',
                          icon: Icons.more_horiz,
                          onSelected: (action) {
                            switch (action) {
                              case 'add':
                                _pickStock(context, ref, selected!);
                              case 'rename':
                                _rename(context, ref, selected!);
                              case 'delete':
                                _delete(context, ref, selected!);
                            }
                          },
                          entries: [
                            const _MenuEntry(value: 'add', label: 'Add stock'),
                            const _MenuEntry(value: 'rename', label: 'Rename'),
                            _MenuEntry(
                              value: 'delete',
                              label: 'Delete',
                              color: tokens.down,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(child: _body(context, ref, lists, selected)),
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    List<Watchlist> lists,
    Watchlist? selected,
  ) {
    final tokens = context.tokens;
    if (lists.isEmpty) {
      return const EmptyView(
        title: 'No watchlists yet',
        body:
            'Use the Watchlist button to create one, then add stocks from the ten available names.',
      );
    }
    if (selected == null || selected.symbols.isEmpty) {
      return EmptyView(
        title: 'This watchlist is empty',
        body: 'Add a stock to start watching its live price.',
        actionLabel: 'Add stock',
        onAction: selected == null
            ? null
            : () => _pickStock(context, ref, selected),
      );
    }
    final symbols = selected.symbols;
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      padding: EdgeInsets.fromLTRB(
        tokens.pagePadding,
        0,
        tokens.pagePadding,
        tokens.buttonHeight +
            tokens.pagePadding +
            MediaQuery.viewPaddingOf(context).bottom +
            tokens.buttonHeight +
            tokens.pagePadding,
      ),
      itemCount: symbols.length,
      onReorderItem: (oldIndex, newIndex) async {
        final result = await ref
            .read(portfolioProvider.notifier)
            .reorderWatchlist(selected.id, oldIndex, newIndex);
        if (result.error != null && context.mounted) {
          _showError(context, result.error!);
        }
      },
      itemBuilder: (context, index) {
        final symbol = symbols[index];
        return Padding(
          key: ValueKey(symbol),
          padding: EdgeInsets.only(bottom: tokens.cardGap),
          child: Row(
            children: [
              Expanded(
                child: StockRow(
                  symbol: symbol,
                  index: index,
                  onTap: () => context.push(Routes.trade(symbol)),
                ),
              ),
              Appear(
                pop: true,
                delay: Appear.stagger(index),
                child: IconButton(
                  tooltip: 'Remove $symbol',
                  onPressed: () async {
                    final result = await ref
                        .read(portfolioProvider.notifier)
                        .removeSymbol(selected.id, symbol);
                    if (result.error != null && context.mounted) {
                      _showError(context, result.error!);
                    }
                  },
                  icon: Icon(Icons.close, color: tokens.textSecondary),
                ),
              ),
              Appear(
                pop: true,
                delay: Appear.stagger(index),
                child: ReorderableDragStartListener(
                  index: index,
                  child: Icon(Icons.drag_handle, color: tokens.textSecondary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MenuEntry {
  const _MenuEntry({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;
}

class _WatchlistMenu extends StatelessWidget {
  const _WatchlistMenu({
    required this.tooltip,
    required this.icon,
    required this.onSelected,
    required this.entries,
  });

  final String tooltip;
  final IconData icon;
  final ValueChanged<String> onSelected;
  final List<_MenuEntry> entries;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return PopupMenuButton<String>(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      iconSize: 24,
      style: IconButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size.square(28),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: Alignment.center,
      ),
      color: tokens.listCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.listRadius),
      ),
      onSelected: onSelected,
      icon: Icon(icon, color: tokens.textSecondary),
      itemBuilder: (context) {
        return [
          for (final entry in entries)
            PopupMenuItem(
              value: entry.value,
              child: Text(
                entry.label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: entry.color ?? tokens.textPrimary,
                ),
              ),
            ),
        ];
      },
    );
  }
}

Future<void> _create(BuildContext context, WidgetRef ref) async {
  final name = await _askName(
    context,
    title: 'New watchlist',
    action: 'Create',
  );
  if (name == null || !context.mounted) return;
  final result = await ref
      .read(portfolioProvider.notifier)
      .createWatchlist(name);
  if (!context.mounted) return;
  if (result.error != null) {
    _showError(context, result.error!);
    return;
  }
  final id = result.referenceId;
  if (id != null) ref.read(selectedWatchlistProvider.notifier).select(id);
}

Future<void> _rename(
  BuildContext context,
  WidgetRef ref,
  Watchlist list,
) async {
  final name = await _askName(
    context,
    title: 'Rename watchlist',
    action: 'Save',
    initial: list.name,
  );
  if (name == null || !context.mounted) return;
  final result = await ref
      .read(portfolioProvider.notifier)
      .renameWatchlist(list.id, name);
  if (result.error != null && context.mounted)
    _showError(context, result.error!);
}

Future<void> _delete(
  BuildContext context,
  WidgetRef ref,
  Watchlist list,
) async {
  final tokens = context.tokens;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return Dialog(
        child: Padding(
          padding: EdgeInsets.all(tokens.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delete ${list.name}?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: tokens.cardGap),
              Text(
                'The stocks stay available everywhere else.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: tokens.pagePadding),
              PrimaryButton(
                label: 'Delete',
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (confirmed != true || !context.mounted) return;
  final result = await ref
      .read(portfolioProvider.notifier)
      .deleteWatchlist(list.id);
  if (result.error != null && context.mounted)
    _showError(context, result.error!);
}

Future<void> _pickStock(
  BuildContext context,
  WidgetRef ref,
  Watchlist list,
) async {
  final tokens = context.tokens;
  final symbol = await showDialog<String>(
    context: context,
    builder: (context) {
      return Dialog(
        child: Padding(
          padding: EdgeInsets.all(tokens.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add a stock',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: tokens.cardGap),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.45,
                child: ListView.separated(
                  itemCount: StockCatalog.symbols.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(height: tokens.cardGap),
                  itemBuilder: (context, index) {
                    final item = StockCatalog.symbols[index];
                    final added = list.symbols.contains(item);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        item,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        added ? 'Already added' : StockCatalog.nameOf(item),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      onTap: added
                          ? null
                          : () => Navigator.of(context).pop(item),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (symbol == null || !context.mounted) return;
  final result = await ref
      .read(portfolioProvider.notifier)
      .addSymbol(list.id, symbol);
  if (result.error != null && context.mounted)
    _showError(context, result.error!);
}

Future<String?> _askName(
  BuildContext context, {
  required String title,
  required String action,
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (context) {
      return _NameDialog(title: title, action: action, initial: initial);
    },
  );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.action,
    required this.initial,
  });

  final String title;
  final String action;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Dialog(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(tokens.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: tokens.cardGap),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLines: 1,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Name'),
                onSubmitted: (value) => Navigator.of(context).pop(value),
              ),
              SizedBox(height: tokens.pagePadding),
              PrimaryButton(
                label: widget.action,
                onPressed: () => Navigator.of(context).pop(_controller.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
