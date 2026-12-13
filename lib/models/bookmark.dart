class BookmarkDeck {
  final String slug;
  final String name;
  final String archetype;

  const BookmarkDeck({
    required this.slug,
    required this.name,
    this.archetype = '',
  });
}
