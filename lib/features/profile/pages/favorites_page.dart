import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okshort/core/models/liked_movie_entry.dart';
import 'package:okshort/core/theme/app_colors.dart';
import 'package:okshort/features/movie_detail/pages/movie_detail_page.dart';
import 'package:okshort/features/watchlist/cubit/watchlist_cubit.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        title: const Text(
          'Phim Yêu Thích',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: BlocBuilder<WatchlistCubit, List<LikedMovieEntry>>(
        builder: (context, movies) {
          if (movies.isEmpty) return _buildEmpty();
          return _buildGrid(context, movies);
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_border, color: AppColors.textSecondary, size: 64),
          const SizedBox(height: 16),
          const Text(
            'Chưa có phim yêu thích',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Nhấn ★ khi xem phim để lưu vào đây',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<LikedMovieEntry> movies) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.62,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
      ),
      itemCount: movies.length,
      itemBuilder: (context, i) => _FavoriteCard(entry: movies[i]),
    );
  }
}

// ── Favorite card ─────────────────────────────────────────────────────────────

class _FavoriteCard extends StatelessWidget {
  final LikedMovieEntry entry;
  const _FavoriteCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MovieDetailPage(slug: entry.slug),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: entry.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        Container(color: AppColors.surfaceVariant),
                    errorWidget: (_, _, _) => Container(
                      color: AppColors.surfaceVariant,
                      child: const Icon(
                        Icons.movie,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (entry.isHot)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'HOT',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  // Star badge
                  const Positioned(
                    top: 6,
                    right: 6,
                    child: Icon(Icons.star, color: AppColors.primary, size: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.3,
            ),
          ),
          if (entry.episodeLabel.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              entry.episodeLabel,
              style: const TextStyle(color: AppColors.primary, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}
