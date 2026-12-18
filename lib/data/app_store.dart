import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

class AppStore extends ChangeNotifier {
  AppStore({required this.client, required this.user});

  final SupabaseClient client;
  final User user;
  final List<MediaEntry> entries = [];
  String profileName = '';
  bool isLoading = true;
  String? loadError;

  Future<void> load() async {
    isLoading = true;
    loadError = null;
    notifyListeners();
    try {
      final profile = await client
          .from('profiles')
          .select('display_name')
          .eq('id', user.id)
          .maybeSingle();
      profileName = (profile?['display_name'] as String?) ??
          (user.userMetadata?['display_name'] as String?) ??
          user.email?.split('@').first ??
          'Anime Generation';

      final rows = await client
          .from('media_entries')
          .select()
          .order('created_at', ascending: false);
      final statusRows = rows.isEmpty
          ? <Map<String, dynamic>>[]
          : await client
              .from('user_media_status')
              .select('media_entry_id, in_list, is_favorite, tier')
              .eq('user_id', user.id)
              .inFilter(
                'media_entry_id',
                rows.map((row) => row['id'] as int).toList(),
              );
      final statuses = {
        for (final row in statusRows)
          row['media_entry_id'] as int: row
      };
      final profileIds = rows
          .map((row) => row['owner_id'] as String)
          .toSet()
          .toList();
      final profileRows = profileIds.isEmpty
          ? <Map<String, dynamic>>[]
          : await client
              .from('profiles')
              .select('id, display_name')
              .inFilter('id', profileIds);
      final names = {
        for (final row in profileRows)
          row['id'] as String: row['display_name'] as String
      };

      entries
        ..clear()
        ..addAll(
          rows.map(
            (row) => MediaEntry(
              id: (row['id'] as int).toString(),
              ownerId: row['owner_id'] as String,
              ownerName: names[row['owner_id']] ?? 'Usuário',
              title: row['title'] as String,
              type: row['media_type'] == 'anime'
                  ? MediaType.anime
                  : MediaType.manga,
              isInMyList:
                  (statuses[row['id']]?['in_list'] as bool?) ??
                      row['owner_id'] == user.id,
              isFavorite:
                  (statuses[row['id']]?['is_favorite'] as bool?) ?? false,
              tier: statuses[row['id']]?['tier'] as String?,
            ),
          ),
        );

      await _loadComments();
      isLoading = false;
      notifyListeners();
    } on Exception catch (error) {
      isLoading = false;
      loadError = error.toString();
      notifyListeners();
    }
  }

  Future<void> _loadComments() async {
    if (entries.isEmpty) return;
    final commentRows = await client
        .from('media_comments')
        .select('id, media_entry_id, author_id, body')
        .inFilter(
          'media_entry_id',
          entries.map((entry) => int.parse(entry.id)).toList(),
        )
        .order('created_at', ascending: false);
    if (commentRows.isEmpty) return;

    final commentIds = commentRows.map((row) => row['id'] as int).toList();
    final authorIds =
        commentRows.map((row) => row['author_id'] as String).toSet().toList();
    final profileRows = await client
        .from('profiles')
        .select('id, display_name')
        .inFilter('id', authorIds);
    final names = {
      for (final row in profileRows)
        row['id'] as String: row['display_name'] as String
    };
    final likeRows = await client
        .from('comment_likes')
        .select('comment_id')
        .eq('user_id', user.id)
        .inFilter('comment_id', commentIds);
    final likedIds = likeRows.map((row) => row['comment_id'] as int).toSet();
    final entriesById = {for (final entry in entries) entry.id: entry};

    for (final row in commentRows) {
      final entry = entriesById[(row['media_entry_id'] as int).toString()];
      if (entry == null) continue;
      entry.comments.add(
        MediaComment(
          id: (row['id'] as int).toString(),
          authorName: names[row['author_id']] ?? 'Usuário',
          text: row['body'] as String,
          isLiked: likedIds.contains(row['id']),
        ),
      );
    }
  }

  Future<bool> addEntry(String title, MediaType type) async {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty ||
        entries.any(
          (entry) =>
              entry.ownerId == user.id &&
              entry.type == type &&
              entry.title.toLowerCase() == normalizedTitle.toLowerCase(),
        )) {
      return false;
    }

    final row = await client.from('media_entries').insert({
      'owner_id': user.id,
      'title': normalizedTitle,
      'media_type': type.name,
    }).select('id').single();
    await client.from('user_media_status').insert({
      'media_entry_id': row['id'],
      'user_id': user.id,
      'in_list': true,
    });
    await load();
    return true;
  }

  Future<void> setInMyList(MediaEntry entry, bool inList) async {
    await client.from('user_media_status').upsert({
      'media_entry_id': int.parse(entry.id),
      'user_id': user.id,
      'in_list': inList,
      'is_favorite': inList && entry.isFavorite,
      'tier': inList ? entry.tier : null,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'media_entry_id,user_id');
    entry.isInMyList = inList;
    if (!inList) {
      entry.isFavorite = false;
      entry.tier = null;
    }
    notifyListeners();
  }

  Future<void> toggleFavorite(MediaEntry entry) async {
    final nextValue = !entry.isFavorite;
    await client.from('user_media_status').upsert({
      'media_entry_id': int.parse(entry.id),
      'user_id': user.id,
      'in_list': true,
      'is_favorite': nextValue,
      'tier': entry.tier,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'media_entry_id,user_id');
    entry.isInMyList = true;
    entry.isFavorite = nextValue;
    notifyListeners();
  }

  Future<void> setTier(MediaEntry entry, String? tier) async {
    await client.from('user_media_status').upsert({
      'media_entry_id': int.parse(entry.id),
      'user_id': user.id,
      'in_list': true,
      'is_favorite': entry.isFavorite,
      'tier': tier,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'media_entry_id,user_id');
    entry.isInMyList = true;
    entry.tier = tier;
    notifyListeners();
  }

  Future<void> deleteEntry(MediaEntry entry) async {
    if (entry.ownerId != user.id) return;
    await client.from('media_entries').delete().eq('id', int.parse(entry.id));
    entries.remove(entry);
    notifyListeners();
  }

  Future<void> addComment(MediaEntry entry, String text) async {
    final normalizedText = text.trim();
    if (normalizedText.isEmpty) return;
    final row = await client
        .from('media_comments')
        .insert({
          'media_entry_id': int.parse(entry.id),
          'author_id': user.id,
          'body': normalizedText,
        })
        .select('id')
        .single();
    entry.comments.insert(
      0,
      MediaComment(
        id: (row['id'] as int).toString(),
        authorName: profileName,
        text: normalizedText,
        isLiked: false,
      ),
    );
    notifyListeners();
  }

  Future<void> toggleCommentLike(MediaComment comment) async {
    final commentId = int.parse(comment.id);
    if (comment.isLiked) {
      await client
          .from('comment_likes')
          .delete()
          .eq('comment_id', commentId)
          .eq('user_id', user.id);
    } else {
      await client.from('comment_likes').insert({
        'comment_id': commentId,
        'user_id': user.id,
      });
    }
    comment.isLiked = !comment.isLiked;
    notifyListeners();
  }

  Future<void> setProfileName(String value) async {
    final normalizedName = value.trim();
    if (normalizedName.isEmpty || normalizedName.length > 40) return;
    await client.from('profiles').upsert({
      'id': user.id,
      'display_name': normalizedName,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
    profileName = normalizedName;
    notifyListeners();
  }
}
