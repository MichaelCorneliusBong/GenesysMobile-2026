import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/bookmark_repository.dart';
import '../models/deck.dart';
import '../providers/catalog_providers.dart';
import '../utils/text_utils.dart';
import '../widgets/async_states.dart';
import '../widgets/html_content.dart';
import '../widgets/network_art.dart';
import 'card_detail_page.dart';
import '../theme/app_theme.dart';

class DeckDetailPage extends ConsumerStatefulWidget {
  final int deckId;
  final DeckModel? initialDeck;

  const DeckDetailPage({
    super.key,
    required this.deckId,
    this.initialDeck,
  });

  @override
  ConsumerState<DeckDetailPage> createState() => _DeckDetailPageState();
}

class _DeckDetailPageState extends ConsumerState<DeckDetailPage> {
  final AuthRepository _authRepo = AuthRepository();
  late final BookmarkRepository _bookmarkRepo =
      BookmarkRepository(_authRepo.session);

  bool _bookmarked = false;
  bool _bookmarkBusy = false;
  String? _deckSlug;

  @override
  void initState() {
    super.initState();
    _deckSlug = widget.initialDeck?.slug;
    unawaited(_loadBookmark());
  }

  Future<String?> _resolveSlug() async {
    final known = _deckSlug;
    if (known != null && known.isNotEmpty) return known;
    final initial = widget.initialDeck?.slug;
    if (initial != null && initial.isNotEmpty) {
      _deckSlug = initial;
      return initial;
    }
    try {
      final deck = await ref.read(deckDetailProvider(widget.deckId).future);
      final slug = deck?.slug;
      if (slug != null && slug.isNotEmpty) {
        _deckSlug = slug;
        return slug;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> _loadBookmark() async {
    if (!_authRepo.isLoggedIn) return;
    final slug = await _resolveSlug();
    if (slug == null) return;
    try {
      final slugs = await _bookmarkRepo.fetchBookmarkSlugs();
      if (!mounted) return;
      setState(() => _bookmarked = slugs.contains(slug));
    } on BookmarkException {
      return;
    }
  }

  Future<void> _toggleBookmark() async {
    if (_bookmarkBusy) return;

    if (!_authRepo.isLoggedIn) {
      await Navigator.pushNamed(context, '/login');
      if (!mounted || !_authRepo.isLoggedIn) return;
      await _loadBookmark();
      return;
    }

    final slug = await _resolveSlug();
    if (slug == null) {
      _showSnack('This deck can not be bookmarked right now.');
      return;
    }

    setState(() => _bookmarkBusy = true);
    try {
      final saved = await _bookmarkRepo.toggleBookmark(slug);
      if (!mounted) return;
      setState(() => _bookmarked = saved);
      _showSnack(saved ? 'Deck saved to bookmarks.' : 'Bookmark removed.');
    } on BookmarkException catch (error) {
      if (!mounted) return;
      _showSnack(error.message);
    } finally {
      if (mounted) setState(() => _bookmarkBusy = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deckAsync = ref.watch(deckDetailProvider(widget.deckId));

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        foregroundColor: context.colors.text,
        title: const Text(
          'DECK DETAIL',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _bookmarkBusy ? null : _toggleBookmark,
            tooltip: _bookmarked ? 'Remove bookmark' : 'Save deck',
            icon: _bookmarkBusy
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.colors.accent,
                    ),
                  )
                : Icon(
                    _bookmarked
                        ? Icons.bookmark
                        : Icons.bookmark_outline,
                    color: _bookmarked
                        ? context.colors.accent
                        : context.colors.text,
                  ),
          ),
        ],
      ),
      body: deckAsync.when(
        loading: () => widget.initialDeck != null
            ? _DeckBody(deck: widget.initialDeck!, refreshing: true)
            : const LoadingBlock(height: 320, label: 'LOADING DECK...'),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: ErrorStateCard(
            error: error,
            onRetry: () => ref.invalidate(deckDetailProvider(widget.deckId)),
          ),
        ),
        data: (deck) {
          final data = deck ?? widget.initialDeck;
          if (data == null) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyListState(
                icon: Icons.style_outlined,
                title: 'DECK UNAVAILABLE',
                description:
                    'Deck not found or is not currently published.',
              ),
            );
          }
          return _DeckBody(deck: data);
        },
      ),
    );
  }
}

class _DeckBody extends StatelessWidget {
  final DeckModel deck;
  final bool refreshing;

  const _DeckBody({required this.deck, this.refreshing = false});

  @override
  Widget build(BuildContext context) {
    final roles = [
      DeckCardRole.main,
      DeckCardRole.extra,
      DeckCardRole.side,
    ].where((role) => deck.entriesFor(role).isNotEmpty);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      physics: const BouncingScrollPhysics(),
      children: [
        if (refreshing)
          Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: LinearProgressIndicator(
              minHeight: 2,
              color: context.colors.accent,
              backgroundColor: context.colors.surfaceAlt,
            ),
          ),
        if (deck.archetype != null)
          Text(
            deck.archetype!.name.toUpperCase(),
            style: TextStyle(
              color: context.colors.accent,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        const SizedBox(height: 6),
        Text(
          deck.name,
          style: TextStyle(
            color: context.colors.text,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _InfoChip(
              label: '${deck.computedGenesysPoints} GP',
              highlight: true,
            ),
            _InfoChip(label: deck.difficultyLabel),
            _InfoChip(
              label: '${deck.cardCount > 0 ? deck.cardCount : '—'} cards',
            ),
          ],
        ),
        if (deck.tournamentName != null ||
            deck.author != null ||
            deck.eventDate != null) ...[
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (deck.tournamentName != null)
                  _MetaRow(
                    icon: Icons.emoji_events_outlined,
                    label: deck.placement == null
                        ? deck.tournamentName!
                        : '${deck.tournamentName!} • ${deck.placement}',
                  ),
                if (deck.author != null)
                  _MetaRow(
                    icon: Icons.person_outline,
                    label: 'Author: ${deck.author}',
                  ),
                if (deck.eventDate != null)
                  _MetaRow(
                    icon: Icons.calendar_today_outlined,
                    label: formatDate(deck.eventDate),
                  ),
                if (deck.source != null)
                  _MetaRow(
                    icon: Icons.link,
                    label: deck.source!,
                  ),
              ],
            ),
          ),
        ],
        if (deck.description != null && deck.description!.isNotEmpty) ...[
          const SizedBox(height: 16),
          HtmlContent(
            html: deck.description,
            style: TextStyle(
              color: context.colors.textSoft,
              fontSize: 13,
              height: 1.55,
            ),
          ),
        ],
        const SizedBox(height: 22),
        if (deck.deckCards.isEmpty)
          const EmptyListState(
            icon: Icons.inventory_2_outlined,
            title: 'EMPTY DECK LIST',
            description: 'This deck has no cards list yet.',
          )
        else
          ...roles.map((role) {
            final entries = deck.entriesFor(role);
            final count =
                entries.fold<int>(0, (sum, entry) => sum + entry.quantity);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 3.5,
                        height: 14,
                        decoration: BoxDecoration(
                          color: context.colors.accent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        role.label.toUpperCase(),
                        style: TextStyle(
                          color: context.colors.text,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$count cards',
                        style: TextStyle(
                          color: context.colors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                ...entries.map((entry) => _CardRow(entry: entry)),
                const SizedBox(height: 18),
              ],
            );
          }),
      ],
    );
  }
}

class _CardRow extends StatelessWidget {
  final DeckCardEntry entry;

  const _CardRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final card = entry.card;
    if (card == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CardDetailPage(cardId: card.id, initialCard: card),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: context.colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 48,
              decoration: BoxDecoration(
                color: context.colors.background,
                borderRadius: BorderRadius.circular(3),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: NetworkArt(
                  url: card.imageLink,
                  fit: BoxFit.contain,
                  iconSize: 12,
                  showLabel: false,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 26,
              alignment: Alignment.center,
              child: Text(
                'x${entry.quantity}',
                style: TextStyle(
                  color: context.colors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.colors.text,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    card.type,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.colors.textMuted,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${card.genesysPoints} GP',
              style: TextStyle(
                color: card.genesysPoints > 0
                    ? context.colors.gold
                    : context.colors.textFaint,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final bool highlight;

  const _InfoChip({required this.label, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: highlight ? context.colors.goldSurface : context.colors.chip,
        borderRadius: BorderRadius.circular(4),
        border: highlight
            ? Border.all(color: context.colors.goldBorder.withValues(alpha: 0.5))
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          color:
              highlight ? context.colors.gold : context.colors.textSoft,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.textFaint, size: 14),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: context.colors.textSoft,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
