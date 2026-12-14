import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/card.dart';
import '../providers/catalog_providers.dart';

/// Filter and sort choices for the card database.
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
    this.sort = 'default',
  });

  int get activeCount {
    var count = 0;
    if (type != null) count++;
    if (attribute != null) count++;
    if (level != null) count++;
    if (minGp != null || maxGp != null) count++;
    return count;
  }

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

class CardsViewState {
  final List<CardModel> all;
  final List<CardModel> filtered;
  final String query;
  final CardFilters filters;
  final int visibleCount;

  const CardsViewState({
    required this.all,
    required this.filtered,
    required this.query,
    required this.filters,
    required this.visibleCount,
  });

  List<CardModel> get visible => filtered.take(visibleCount).toList();

  bool get hasMore => visible.length < filtered.length;
}

/// ViewModel for the card database page: search, filter, sort and paging.
class CardsViewModel extends AsyncNotifier<CardsViewState> {
  static const int pageSize = 50;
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

  String _query = '';
  CardFilters _filters = const CardFilters();

  @override
  Future<CardsViewState> build() async {
    final cards = await ref.watch(cardsProvider.future);
    return _compute(cards);
  }

  CardsViewState _compute(List<CardModel> cards) {
    final query = _query.trim().toLowerCase();
    final filtered = cards.where((card) {
      if (query.isNotEmpty) {
        final haystack =
            '${card.name} ${card.type} ${card.race ?? ''} '
                    '${card.attributeName ?? card.attribute ?? ''} '
                    '${card.description ?? ''}'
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
        filtered.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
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
      case 'default':
        break;
      default:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }

    return CardsViewState(
      all: cards,
      filtered: filtered,
      query: _query,
      filters: _filters,
      visibleCount: pageSize,
    );
  }

  int _typeRank(String type) {
    final lower = type.toLowerCase();
    final index = _typeOrder.indexWhere((keyword) => lower.contains(keyword));
    return index == -1 ? _typeOrder.length : index;
  }

  void _update({bool resetPaging = true}) {
    final current = state.valueOrNull;
    if (current == null) return;
    final next = _compute(current.all);
    state = AsyncData(
      resetPaging || next.filtered.length < current.visibleCount
          ? next
          : CardsViewState(
              all: next.all,
              filtered: next.filtered,
              query: next.query,
              filters: next.filters,
              visibleCount: current.visibleCount,
            ),
    );
  }

  void search(String value) {
    if (_query == value) return;
    _query = value;
    _update();
  }

  void applyFilters(CardFilters filters) {
    _filters = filters;
    _update();
  }

  void clearFilters() {
    _filters = CardFilters(sort: _filters.sort);
    _update();
  }

  void loadMore() {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore) return;
    state = AsyncData(
      CardsViewState(
        all: current.all,
        filtered: current.filtered,
        query: current.query,
        filters: current.filters,
        visibleCount: current.visibleCount + pageSize,
      ),
    );
  }

  Future<void> refresh() async {
    ref.invalidate(cardsProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final cards = await ref.read(cardsProvider.future);
      return _compute(cards);
    });
  }

  void retry() {
    ref.invalidate(cardsProvider);
  }
}

final cardsViewModelProvider =
    AsyncNotifierProvider<CardsViewModel, CardsViewState>(CardsViewModel.new);
