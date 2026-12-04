import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Device-local drafts for Need requests. Drafts are scoped to the signed-in
/// account and never appear in the public marketplace until published.
class NeedDraftStore {
  static const retentionPeriod = Duration(days: 30);

  static String _key(String userId) => 'need_request_drafts_$userId';

  static Future<List<Map<String, dynamic>>> load(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key(userId));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final drafts = decoded
          .whereType<Map>()
          .map(Map<String, dynamic>.from)
          .where(_isWithinRetentionPeriod)
          .toList();
      drafts.sort((a, b) => _savedAt(b).compareTo(_savedAt(a)));
      final seen = <String>{};
      drafts.removeWhere((draft) {
        final key = _uniqueKey(draft);
        return key != null && !seen.add(key);
      });
      if (drafts.length != decoded.length) {
        await preferences.setString(_key(userId), jsonEncode(drafts));
      }
      return drafts;
    } catch (_) {
      return const [];
    }
  }

  static DateTime _savedAt(Map<String, dynamic> draft) =>
      DateTime.tryParse(draft['saved_at']?.toString() ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0);

  static String? _uniqueKey(Map<String, dynamic> draft) {
    final kind = draft['kind']?.toString().trim();
    if (kind != null && kind.isNotEmpty) return 'kind:$kind';
    final category = draft['category_slug']?.toString().trim();
    if (category != null && category.isNotEmpty) return 'category:$category';
    return null;
  }

  static Future<Map<String, dynamic>?> findForType(
    String userId, {
    String? kind,
    String? categorySlug,
  }) async {
    final key = _uniqueKey({
      if (kind != null) 'kind': kind,
      if (categorySlug != null) 'category_slug': categorySlug,
    });
    if (key == null) return null;
    for (final draft in await load(userId)) {
      if (_uniqueKey(draft) == key) return draft;
    }
    return null;
  }

  static bool _isWithinRetentionPeriod(Map<String, dynamic> draft) {
    final savedAt = DateTime.tryParse(draft['saved_at']?.toString() ?? '');
    // Keep legacy drafts whose save date is unknown rather than deleting them
    // without a reliable age.
    return savedAt == null ||
        DateTime.now().difference(savedAt) <= retentionPeriod;
  }

  static Future<Map<String, dynamic>> save(
    String userId,
    Map<String, dynamic> draft, {
    String? id,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final drafts = (await load(userId)).toList();
    final key = _uniqueKey(draft);
    final existing = drafts.cast<Map<String, dynamic>?>().firstWhere(
          (item) =>
              item != null &&
              ((id != null && item['draft_id'] == id) ||
                  (id == null && key != null && _uniqueKey(item) == key)),
          orElse: () => null,
        );
    final draftId = id ??
        existing?['draft_id']?.toString() ??
        DateTime.now().microsecondsSinceEpoch.toString();
    final saved = <String, dynamic>{
      ...draft,
      'draft_id': draftId,
      'saved_at': DateTime.now().toIso8601String(),
    };
    drafts.removeWhere((item) =>
        item['draft_id'] == draftId ||
        (key != null && _uniqueKey(item) == key));
    drafts.insert(0, saved);
    await preferences.setString(_key(userId), jsonEncode(drafts));
    return saved;
  }

  static Future<Map<String, dynamic>?> find(
    String userId,
    String draftId,
  ) async {
    for (final draft in await load(userId)) {
      if (draft['draft_id'] == draftId) return draft;
    }
    return null;
  }

  static Future<void> delete(String userId, String draftId) async {
    final preferences = await SharedPreferences.getInstance();
    final drafts = (await load(userId)).toList();
    drafts.removeWhere((draft) => draft['draft_id'] == draftId);
    await preferences.setString(_key(userId), jsonEncode(drafts));
  }
}
