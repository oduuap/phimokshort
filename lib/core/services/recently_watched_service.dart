import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

const _kKey = 'recently_watched_v2';
const _kMaxEntries = 30;

/// Lightweight snapshot of a watched movie/episode.
class RecentlyWatchedEntry {
  final String slug;
  final String title;
  final String imageUrl;
  final int episodeIndex; // 0-based
  final int totalEpisodes;

  const RecentlyWatchedEntry({
    required this.slug,
    required this.title,
    required this.imageUrl,
    required this.episodeIndex,
    required this.totalEpisodes,
  });

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'title': title,
        'imageUrl': imageUrl,
        'episodeIndex': episodeIndex,
        'totalEpisodes': totalEpisodes,
      };

  factory RecentlyWatchedEntry.fromJson(Map<String, dynamic> j) =>
      RecentlyWatchedEntry(
        slug: j['slug'] as String? ?? '',
        title: j['title'] as String? ?? '',
        imageUrl: j['imageUrl'] as String? ?? '',
        episodeIndex: j['episodeIndex'] as int? ?? 0,
        totalEpisodes: j['totalEpisodes'] as int? ?? 0,
      );

  String get episodeLabel {
    if (totalEpisodes <= 1) return 'Đã xem';
    return 'Tập ${episodeIndex + 1} / $totalEpisodes';
  }

  double get progress =>
      totalEpisodes <= 0 ? 0 : (episodeIndex + 1) / totalEpisodes;
}

class RecentlyWatchedService {
  // ── Write ───────────────────────────────────────────────────────────────────

  /// Saves the entry as the most recent. Deduplicates by slug, caps at 30.
  static Future<void> save(RecentlyWatchedEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await loadAll();
    final updated = [
      entry,
      ...list.where((e) => e.slug != entry.slug),
    ].take(_kMaxEntries).toList();
    await prefs.setString(_kKey, _encode(updated));
  }

  // ── Read ────────────────────────────────────────────────────────────────────

  /// Returns the most-recently watched entry (for the home mini-bar).
  static Future<RecentlyWatchedEntry?> load() async {
    final list = await loadAll();
    return list.isEmpty ? null : list.first;
  }

  /// Returns the full history list, most recent first.
  static Future<List<RecentlyWatchedEntry>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => RecentlyWatchedEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ── Delete ──────────────────────────────────────────────────────────────────

  /// Removes a single entry by slug.
  static Future<void> remove(String slug) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await loadAll();
    final updated = list.where((e) => e.slug != slug).toList();
    await prefs.setString(_kKey, _encode(updated));
  }

  /// Clears the entire history.
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kKey);
  }

  // ── Private ─────────────────────────────────────────────────────────────────

  static String _encode(List<RecentlyWatchedEntry> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());
}
