import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/card.dart';
import '../viewmodels/cards_view_model.dart';
import '../widgets/async_states.dart';
import '../widgets/card_grid_item.dart';
import '../widgets/header_section.dart';
import '../widgets/section_badge.dart';
import '../widgets/skeleton.dart';
import 'card_detail_page.dart';
import '../theme/app_theme.dart';
import '../viewmodels/error_message.dart';

class CardsPage extends ConsumerStatefulWidget {
  const CardsPage({super.key});

  @override
  ConsumerState<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends ConsumerState<CardsPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(cardsViewModelProvider.notifier).loadMore();
    }
  }

  Future<void> _openFilters(
    CardFilters initial,
    List<CardModel> cards,
  ) async {
    final result = await showModalBottomSheet<CardFilters>(
      context: context,
      backgroundColor: context.colors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _CardFilterSheet(
        initial: initial,
        cards: cards,
      ),
    );
    if (result != null) {
      ref.read(cardsViewModelProvider.notifier).applyFilters(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(cardsViewModelProvider);
    final query = cardsAsync.valueOrNull?.query ?? '';

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          physics: const BouncingScrollPhysics(),
          children: [
            const HeaderSection(),
            const SizedBox(height: 20),
            const SectionBadge(label: 'CARD DATABASE'),
            const SizedBox(height: 12),
            Text(
              'Search Cards',
              style: TextStyle(
                color: context.colors.text,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Browse every available card in the Genesys format database.',
              style: TextStyle(
                color: context.colors.textMuted,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _searchController,
              onChanged: (value) =>
                  ref.read(cardsViewModelProvider.notifier).search(value),
              textInputAction: TextInputAction.search,
              style: TextStyle(color: context.colors.text, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search cards by name, type, or effect...',
                hintStyle: TextStyle(
                  color: context.colors.textFaint,
                  fontSize: 13,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: context.colors.textFaint,
                  size: 18,
                ),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: Icon(
                          Icons.close,
                          color: context.colors.textFaint,
                          size: 16,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(cardsViewModelProvider.notifier)
                              .search('');
                        },
                      ),
                filled: true,
                fillColor: context.colors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: context.colors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: context.colors.accent),
                ),
              ),
            ),
            const SizedBox(height: 16),
            cardsAsync.when(
              loading: () => const SkeletonCardGrid(itemCount: 4),
              error: (error, _) => ErrorStateCard(
                message: errorMessage(error),
                onRetry: () =>
                    ref.read(cardsViewModelProvider.notifier).retry(),
              ),
              data: (viewState) {
                final filtered = viewState.filtered;
                final visible = viewState.visible;
                final filters = viewState.filters;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.tune,
                              color: filters.activeCount > 0
                                  ? context.colors.accent
                                  : context.colors.textMuted,
                              size: 18,
                            ),
                            onPressed: () =>
                                _openFilters(filters, viewState.all),
                          ),
                          if (filters.activeCount > 0)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: context.colors.accent,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${filters.activeCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (filters.activeCount > 0) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => ref
                              .read(cardsViewModelProvider.notifier)
                              .clearFilters(),
                          icon: const Icon(Icons.clear_all, size: 14),
                          label: const Text('Reset filter'),
                          style: TextButton.styleFrom(
                            foregroundColor: context.colors.textMuted,
                            textStyle: const TextStyle(fontSize: 11),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (filtered.isEmpty)
                      const EmptyListState(
                        icon: Icons.search_off,
                        title: 'NO CARDS FOUND',
                        description:
                            'Try other keywords or filters to find cards.',
                      )
                    else ...[
                      _buildGrid(visible),
                      if (viewState.hasMore) ...[
                        const SizedBox(height: 16),
                        const SkeletonCardGrid(itemCount: 2),
                      ],
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(List<CardModel> cards) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.66,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return CardGridItem(
          card: card,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CardDetailPage(cardId: card.id, initialCard: card),
            ),
          ),
        );
      },
    );
  }
}

class _CardFilterSheet extends StatefulWidget {
  final CardFilters initial;
  final List<CardModel> cards;

  const _CardFilterSheet({required this.initial, required this.cards});

  @override
  State<_CardFilterSheet> createState() => _CardFilterSheetState();
}

class _CardFilterSheetState extends State<_CardFilterSheet> {
  late CardFilters _draft;
  late final List<String> _types;
  late final List<String> _attributes;
  late final List<int> _levels;

  final TextEditingController _minController = TextEditingController();
  final TextEditingController _maxController = TextEditingController();

  static const List<String> _sortOptions = [
    'default',
    'name_asc',
    'name_desc',
    'gp_desc',
    'gp_asc',
    'type',
  ];

  @override
  void initState() {
    super.initState();
    _draft = widget.initial;
    _types = widget.cards.map((card) => card.type).toSet().toList()..sort();
    _attributes = widget.cards
        .map((card) => card.attributeName ?? card.attribute)
        .whereType<String>()
        .toSet()
        .toList()
      ..sort();
    _levels = widget.cards
        .map((card) => card.level)
        .whereType<int>()
        .toSet()
        .toList()
      ..sort();
    _minController.text = _draft.minGp?.toString() ?? '';
    _maxController.text = _draft.maxGp?.toString() ?? '';
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Cards',
              style: TextStyle(
                color: context.colors.text,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _label('TYPE'),
            _chips(
              values: _types,
              selected: _draft.type,
              onSelected: (value) => setState(() {
                _draft = value == null
                    ? _draft.copyWith(clearType: true)
                    : _draft.copyWith(type: value);
              }),
            ),
            _label('ATTRIBUTE'),
            _chips(
              values: _attributes,
              selected: _draft.attribute,
              onSelected: (value) => setState(() {
                _draft = value == null
                    ? _draft.copyWith(clearAttribute: true)
                    : _draft.copyWith(attribute: value);
              }),
            ),
            _label('LEVEL'),
            _chips(
              values: _levels.map((level) => 'Lv $level').toList(),
              selected: _draft.level == null ? null : 'Lv ${_draft.level}',
              onSelected: (value) => setState(() {
                _draft = value == null
                    ? _draft.copyWith(clearLevel: true)
                    : _draft.copyWith(
                        level: int.tryParse(value.replaceAll('Lv ', '')),
                      );
              }),
            ),
            _label('GENESYS POINTS'),
            Row(
              children: [
                Expanded(
                  child: _numberField(_minController, 'Min GP', (value) {
                    _draft = _draft.copyWith(minGp: value);
                  }),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _numberField(_maxController, 'Max GP', (value) {
                    _draft = _draft.copyWith(maxGp: value);
                  }),
                ),
              ],
            ),
            _label('SORT'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final sort in _sortOptions)
                  ChoiceChip(
                    label: Text(_sortLabel(sort)),
                    selected: _draft.sort == sort,
                    onSelected: (_) => setState(() {
                      _draft = _draft.copyWith(sort: sort);
                    }),
                    backgroundColor: context.colors.chip,
                    selectedColor: context.colors.accentSurface,
                    labelStyle: TextStyle(
                      color: _draft.sort == sort
                          ? context.colors.accent
                          : context.colors.textSoft,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: _draft.sort == sort
                          ? context.colors.accentBorder
                          : context.colors.border,
                    ),
                    showCheckmark: false,
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () {
                        _minController.clear();
                        _maxController.clear();
                        _draft = CardFilters(sort: _draft.sort);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.colors.text,
                        side: BorderSide(color: context.colors.borderStrong),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text('RESET'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, _draft),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.colors.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'APPLY',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _sortLabel(String sort) {
    switch (sort) {
      case 'name_asc':
        return 'Name A–Z';
      case 'name_desc':
        return 'Name Z–A';
      case 'gp_desc':
        return 'GP High → Low';
      case 'gp_asc':
        return 'GP Low → High';
      case 'type':
        return 'Type';
      default:
        return 'Default';
    }
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: context.colors.textFaint,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _chips({
    required List<String> values,
    required String? selected,
    required ValueChanged<String?> onSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip('All', selected == null, () => onSelected(null)),
        for (final value in values)
          _chip(value, selected == value, () => onSelected(value)),
      ],
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? context.colors.accentSurface : context.colors.chip,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: active ? context.colors.accentBorder : context.colors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? context.colors.accent : context.colors.textSoft,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _numberField(
    TextEditingController controller,
    String hint,
    ValueChanged<int?> onChanged,
  ) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        setState(() => onChanged(int.tryParse(value)));
      },
      style: TextStyle(color: context.colors.text, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: context.colors.textFaint, fontSize: 12),
        filled: true,
        fillColor: context.colors.chip,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: context.colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: context.colors.accent),
        ),
      ),
    );
  }
}
