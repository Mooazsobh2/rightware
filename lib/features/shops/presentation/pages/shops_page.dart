import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/shops_cubit.dart';
import '../cubit/shops_state.dart';
import '../widgets/shop_card.dart';

class ShopsPage extends StatefulWidget {
  const ShopsPage({super.key});

  @override
  State<ShopsPage> createState() => _ShopsPageState();
}

class _ShopsPageState extends State<ShopsPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ShopsCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery Shops'),
        actions: [
          BlocBuilder<ShopsCubit, ShopsState>(
            buildWhen: (p, n) =>
                p.query != n.query || p.openOnly != n.openOnly || p.sort != n.sort,
            builder: (context, state) {
              return IconButton(
                tooltip: 'Clear',
                onPressed: state.hasActiveFilters || state.sort != ShopsSort.etaAsc
                    ? () {
                        _searchController.clear();
                        cubit.clearAll();
                      }
                    : null,
                icon: const Icon(Icons.clear_all),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<ShopsCubit, ShopsState>(
        builder: (context, state) {
          if (state.status == ShopsStatus.loading) {
            return const _LoadingView();
          }

          if (state.status == ShopsStatus.failure) {
            return _ErrorView(
              message: state.errorMessage ?? 'Something went wrong.',
              icon: (state.errorMessage ?? '').contains('SECRET_KEY')
                  ? Icons.lock_outline
                  : Icons.wifi_off,
              onRetry: cubit.load,
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: cubit.onQueryChanged,
                  decoration: InputDecoration(
                    hintText: 'Search by name or description',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: BlocBuilder<ShopsCubit, ShopsState>(
                      buildWhen: (p, n) => p.query != n.query,
                      builder: (context, s) {
                        if (s.query.trim().isEmpty) return const SizedBox.shrink();
                        return IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            cubit.clearQuery();
                          },
                          icon: const Icon(Icons.close),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: BlocBuilder<ShopsCubit, ShopsState>(
                        buildWhen: (p, n) => p.openOnly != n.openOnly,
                        builder: (context, s) {
                          return FilterChip(
                            selected: s.openOnly,
                            label: Text(s.openOnly ? 'Open only' : 'All'),
                            onSelected: (v) => cubit.toggleOpenOnly(v),
                            avatar: Icon(
                              s.openOnly ? Icons.check_circle : Icons.store,
                              size: 18,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    BlocBuilder<ShopsCubit, ShopsState>(
                      buildWhen: (p, n) => p.sort != n.sort,
                      builder: (context, s) {
                        return PopupMenuButton<ShopsSort>(
                          onSelected: cubit.changeSort,
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: ShopsSort.etaAsc,
                              child: Text('Sort: ETA (asc)'),
                            ),
                            PopupMenuItem(
                              value: ShopsSort.minimumOrderAsc,
                              child: Text('Sort: Min order (asc)'),
                            ),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.sort, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  s.sort == ShopsSort.etaAsc
                                      ? 'ETA'
                                      : 'Min order',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.expand_more, size: 18),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<ShopsCubit, ShopsState>(
                  buildWhen: (p, n) =>
                      p.visibleShops != n.visibleShops ||
                      p.allShops != n.allShops ||
                      p.status != n.status ||
                      p.openOnly != n.openOnly ||
                      p.query != n.query,
                  builder: (context, s) {
                    return RefreshIndicator(
                      onRefresh: cubit.load,
                      child: _buildListOrEmpty(context, s, cubit),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildListOrEmpty(BuildContext context, ShopsState s, ShopsCubit cubit) {
    if (s.allShops.isEmpty) {
      return _ScrollableCenter(
        child: _EmptyDataView(onRetry: cubit.load),
      );
    }

    if (s.visibleShops.isEmpty) {
      return _ScrollableCenter(
        child: _NoResultsView(
          canClear: s.hasActiveFilters,
          onClear: () {
            _searchController.clear();
            cubit.clearAll();
          },
        ),
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemBuilder: (context, index) {
        final shop = s.visibleShops[index];
        return ShopCard(shop: shop);
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: s.visibleShops.length,
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final IconData icon;

  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRetry(),
      child: _ScrollableCenter(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 38),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoResultsView extends StatelessWidget {
  final bool canClear;
  final VoidCallback onClear;

  const _NoResultsView({required this.canClear, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off, size: 38),
          const SizedBox(height: 10),
          Text(
            'No results',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Try a different search or clear filters.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (canClear) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.clear),
              label: const Text('Clear filters'),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyDataView extends StatelessWidget {
  final VoidCallback onRetry;

  const _EmptyDataView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.store_mall_directory_outlined, size: 38),
          const SizedBox(height: 10),
          Text(
            'No shops available',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Pull to refresh or try again.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _ScrollableCenter extends StatelessWidget {
  final Widget child;
  const _ScrollableCenter({required this.child});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 120),
        Center(child: child),
        const SizedBox(height: 120),
      ],
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      itemBuilder: (context, index) => _LoadingCard(index: index),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: 6,
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final int index;
  const _LoadingCard({required this.index});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 140, color: base),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 14, width: 190, color: base),
                const SizedBox(height: 10),
                Container(height: 12, width: double.infinity, color: base),
                const SizedBox(height: 6),
                Container(height: 12, width: 260, color: base),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Container(height: 28, color: base)),
                    const SizedBox(width: 8),
                    Expanded(child: Container(height: 28, color: base)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
