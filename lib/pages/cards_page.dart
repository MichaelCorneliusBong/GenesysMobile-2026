import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/card.dart';
import '../providers/catalog_providers.dart';
import '../widgets/async_states.dart';
import '../widgets/card_grid_item.dart';
import '../widgets/header_section.dart';
import '../widgets/section_badge.dart';
import 'card_detail_page.dart';

class CardFilters {
  final String? type;
  final String? attribute;
  final int? level;
  final int? minGp;
  final int? maxGp;
  final String sort;

  const CardFilters({
    this.type,
    this.attribute,
    this.level,
    this.minGp,
    this.maxGp,
    this.sort = 'name_asc',
  });

  int get activeCount {
    var count = 0;
    if (type != null) count++;
    if (attribute != null) count++;
    if (level != null) count++;
    if (minGp != null || maxGp != null) count++;
    return count;
  }

  bool get hasSortOnly => activeCount == 0 && sort == 'name_asc';

  CardFilters copyWith({
    String? type,
    String? attribute,
    int? level,
    int? minGp,
    int? maxGp,
    String? sort,
    bool clearType = false,
    bool clearAttribute = false,
    bool clearLevel = false,
    bool clearGp = false,
  }) {
    return CardFilters(
      type: clearType ? null : (type ?? this.type),
      attribute: clearAttribute ? null : (attribute ?? this.attribute),
      level: clearLevel ? null : (level ?? this.level),
      minGp: clearGp ? null : (minGp ?? this.minGp),
      maxGp: clearGp ? null : (maxGp ?? this.maxGp),
      sort: sort ?? this.sort,
    );
  }
}

class CardsPage extends ConsumerStatefulWidget {
  const CardsPage({super.key});

  @override
  ConsumerState<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends ConsumerState<CardsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  CardFilters _filters = const CardFilters();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Urutan tipe yang sama dengan halaman kartu di web GenesysMeta.
  static const List<String> _typeOrder = [
    'normal',
    'ritual',
    'effect',
    'tuner',
    'fusion',
    'synchro',
    'xyz',
    'pendulum',
    'link',
    'spell',
    'trap',
  ];

  int _typeRank(String type) {
    final lower = type.toLowerCase();
    final index =
        _typeOrder.indexWhere((keyword) => lower.contains(keyword));
    return index == -1 ? _typeOrder.length : index;
  }

  List<CardModel> _apply(List<CardModel> cards) {
    final query = _query.trim().toLowerCase();
    final filtered = cards.where((card) {
      if (query.isNotEmpty) {
        final haystack = '${card.name} ${card.type} ${card.race ?? ''}'
            .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      if (_filters.type != null && card.type != _filters.type) return false;
      if (_filters.attribute != null &&
          (card.attributeName ?? card.attribute) != _filters.attribute) {
        return false;
      }
      if (_filters.level != null && card.level != _filters.level) return false;
      if (_filters.minGp != null && card.genesysPoints < _filters.minGp!) {
        return false;
      }
      if (_filters.maxGp != null && card.genesysPoints > _filters.maxGp!) {
        return false;
      }
      return true;
    }).toList();

    switch (_filters.sort) {
      case 'name_desc':
        filtered.sort((a, b) => b.name.toLowerCase().compareTo(
              a.name.toLowerCase(),
            ));
        break;
      case 'gp_desc':
        filtered.sort((a, b) {
          final gp = b.genesysPoints.compareTo(a.genesysPoints);
          return gp != 0 ? gp : a.name.compareTo(b.name);
        });
        break;
      case 'gp_asc':
        filtered.sort((a, b) {
          final gp = a.genesysPoints.compareTo(b.genesysPoints);
          return gp != 0 ? gp : a.name.compareTo(b.name);
        });
        break;
      case 'type':
        filtered.sort((a, b) {
          final rank = _typeRank(a.type).compareTo(_typeRank(b.type));
          return rank != 0 ? rank : a.name.compareTo(b.name);
        });
        break;
      default:
        filtered.sort((a, b) => a.name.toLowerCase().compareTo(
              b.name.toLowerCase(),
            ));
    }
    return filtered;
  }

  Future<void> _openFilters(List<CardModel> cards) async {
    final result = await showModalBottomSheet<CardFilters>(
      context: context,
      backgroundColor: const Color(0xFF14141A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _CardFilterSheet(
        initial: _filters,
        cards: cards,
      ),
    );
    if (result != null) {
      setState(() => _filters = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(cardsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          physics: const BouncingScrollPhysics(),
          children: [
            const HeaderSection(),
            const SizedBox(height: 20),
            const SectionBadge(label: 'CARD DATABASE'),
            const SizedBox(height: 12),
            const Text(
              'Search Cards',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Browse every available card in the Genesys format database.',
              style: TextStyle(
                color: Color(0xFF9E9EA8),
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search cards by name, type, or effect...',
                hintStyle: const TextStyle(
                  color: Color(0xFF5A5A66),
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF6E6E7A),
                  size: 18,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Color(0xFF6E6E7A),
                          size: 16,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                fillColor: const Color(0xFF14141A),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFF22222B)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE52E3D)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            cardsAsync.when(
              loading: () => const LoadingBlock(label: 'MEMUAT KARTU...'),
              error: (error, _) => ErrorStateCard(
                error: error,
                onRetry: () => ref.invalidate(cardsProvider),
              ),
              data: (cards) {
                final filtered = _apply(cards);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Showing ${filtered.length} of ${cards.length} results',
                          style: const TextStyle(
                            color: Color(0xFF8E8E9A),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.tune,
                                color: _filters.activeCount > 0
                                    ? const Color(0xFFE52E3D)
                                    : const Color(0xFF8E8E9A),
                                size: 18,
                              ),
                              onPressed: () => _openFilters(cards),
                            ),
                            if (_filters.activeCount > 0)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE52E3D),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${_filters.activeCount}',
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
                      ],
                    ),
                    if (_filters.activeCount > 0) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => setState(() {
                            _filters = CardFilters(sort: _filters.sort);
                          }),
                          icon: const Icon(Icons.clear_all, size: 14),
                          label: const Text('Reset filter'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF9E9EA8),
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
                            'Coba kata kunci atau filter lain untuk menemukan kartu.',
                      )
                    else
                      _buildGrid(filtered),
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
            const Text(
              'Filter Cards',
              style: TextStyle(
                color: Colors.white,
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
                    backgroundColor: const Color(0xFF1F1F28),
                    selectedColor: const Color(0xFF421016),
                    labelStyle: TextStyle(
                      color: _draft.sort == sort
                          ? const Color(0xFFE52E3D)
                          : const Color(0xFFB0B0BD),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: _draft.sort == sort
                          ? const Color(0xFF8B1D28)
                          : const Color(0xFF22222B),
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
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF2A2A35)),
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
                        backgroundColor: const Color(0xFFE52E3D),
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
      case 'name_desc':
        return 'Name Z–A';
      case 'gp_desc':
        return 'GP high → low';
      case 'gp_asc':
        return 'GP low → high';
      case 'type':
        return 'Type';
      default:
        return 'Name A–Z';
    }
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF6E6E7A),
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
          color: active ? const Color(0xFF421016) : const Color(0xFF1F1F28),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: active ? const Color(0xFF8B1D28) : const Color(0xFF22222B),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFFE52E3D) : const Color(0xFFB0B0BD),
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
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF5A5A66), fontSize: 12),
        filled: true,
        fillColor: const Color(0xFF1F1F28),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFF22222B)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE52E3D)),
        ),
      ),
    );
  }
}
