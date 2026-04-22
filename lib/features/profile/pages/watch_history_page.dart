import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:okshort/core/services/recently_watched_service.dart';
import 'package:okshort/core/theme/app_colors.dart';
import 'package:okshort/features/movie_detail/pages/movie_detail_page.dart';

class WatchHistoryPage extends StatefulWidget {
  const WatchHistoryPage({super.key});

  @override
  State<WatchHistoryPage> createState() => _WatchHistoryPageState();
}

class _WatchHistoryPageState extends State<WatchHistoryPage> {
  List<RecentlyWatchedEntry> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await RecentlyWatchedService.loadAll();
    if (mounted) setState(() { _history = list; _loading = false; });
  }

  Future<void> _removeEntry(String slug) async {
    await RecentlyWatchedService.remove(slug);
    setState(() => _history = _history.where((e) => e.slug != slug).toList());
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Xoá lịch sử?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Toàn bộ lịch sử xem sẽ bị xoá. Bạn có chắc không?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huỷ',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá tất cả',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await RecentlyWatchedService.clear();
    setState(() => _history = []);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        title: const Text(
          'Lịch Sử Xem',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (_history.isNotEmpty)
            TextButton(
              onPressed: _clearAll,
              child: const Text(
                'Xoá tất cả',
                style: TextStyle(color: Colors.redAccent, fontSize: 13),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _history.isEmpty
              ? _buildEmpty()
              : _buildList(),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history, color: AppColors.textSecondary, size: 64),
          const SizedBox(height: 16),
          const Text(
            'Chưa có lịch sử xem',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Các phim bạn đã xem sẽ xuất hiện ở đây',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _history.length,
      separatorBuilder: (_, _) =>
          Divider(height: 0, color: AppColors.surfaceVariant, indent: 90),
      itemBuilder: (context, i) => _HistoryItem(
        entry: _history[i],
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MovieDetailPage(
                slug: _history[i].slug,
                initialEpisodeIndex: _history[i].episodeIndex,
              ),
            ),
          );
          _load(); // Refresh progress after returning
        },
        onRemove: () => _removeEntry(_history[i].slug),
      ),
    );
  }
}

// ── History item ─────────────────────────────────────────────────────────────

class _HistoryItem extends StatelessWidget {
  final RecentlyWatchedEntry entry;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _HistoryItem({
    required this.entry,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(entry.slug),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.redAccent,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => onRemove(),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _buildThumbnail(),
              const SizedBox(width: 14),
              Expanded(child: _buildInfo()),
              const SizedBox(width: 8),
              Icon(
                Icons.play_circle_outline,
                color: AppColors.primary,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: entry.imageUrl,
            width: 72,
            height: 96,
            fit: BoxFit.cover,
            placeholder: (_, _) =>
                Container(width: 72, height: 96, color: AppColors.surfaceVariant),
            errorWidget: (_, _, _) => Container(
              width: 72,
              height: 96,
              color: AppColors.surfaceVariant,
              child: const Icon(Icons.movie, color: AppColors.textSecondary),
            ),
          ),
          // Progress bar at the bottom of thumbnail
          if (entry.totalEpisodes > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: LinearProgressIndicator(
                value: entry.progress,
                minHeight: 3,
                backgroundColor: Colors.white24,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                entry.episodeLabel,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        if (entry.totalEpisodes > 1) ...[
          const SizedBox(height: 6),
          Text(
            '${(entry.progress * 100).toInt()}% hoàn thành',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }
}
