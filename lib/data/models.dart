enum MediaType { anime, manga }

class MediaEntry {
  MediaEntry({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.type,
    required this.isInMyList,
    required this.isFavorite,
    required this.tier,
  });

  final String id;
  final String ownerId;
  final String ownerName;
  final String title;
  final MediaType type;
  bool isInMyList;
  bool isFavorite;
  String? tier;
  final List<MediaComment> comments = [];
}

class MediaComment {
  MediaComment({
    required this.id,
    required this.authorName,
    required this.text,
    required this.isLiked,
  });

  final String id;
  final String authorName;
  final String text;
  bool isLiked;
}
