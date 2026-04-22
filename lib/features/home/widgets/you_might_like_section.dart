import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:okshort/core/models/movie.dart';
import 'package:okshort/core/theme/app_colors.dart';

class YouMightLikeSection extends StatelessWidget {
  final List<Movie> movies;
  final void Function(Movie) onTap;
  final double topSpacing;

  const YouMightLikeSection({
    super.key,
    required this.movies,
    required this.onTap,
    this.topSpacing = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.length < 5) return const SizedBox.shrink();
    final featured = movies[0];
    final ranked = movies.sublist(1, 5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (topSpacing > 0) SizedBox(height: topSpacing),
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: Text(
            'Bạn có thể thích',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FeaturedCard(movie: featured, onTap: () => onTap(featured)),
                const SizedBox(width: 10),
                Expanded(child: _GoiYCard(movies: ranked, onTap: onTap)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ── Featured card (left) ──────────────────────────────────────────────────────

class _FeaturedCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const _FeaturedCard({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 160,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: movie.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(
                      color: AppColors.surfaceVariant,
                    ),
                    errorWidget: (_, _, _) => Container(
                      color: AppColors.surfaceVariant,
                      child: const Icon(Icons.movie_outlined,
                          color: AppColors.textSecondary),
                    ),
                  ),
                  // Bottom gradient + view count
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(8, 24, 8, 6),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black87, Colors.transparent],
                        ),
                      ),
                      child: movie.viewCount != null
                          ? Row(
                              children: [
                                const Icon(Icons.play_arrow,
                                    color: Colors.white, size: 13),
                                const SizedBox(width: 2),
                                Text(
                                  _fmt(movie.viewCount!),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 11),
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  // HOT badge
                  if (movie.isHot)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            bottomRight: Radius.circular(8),
                          ),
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
                ],
              ),
            ),
            ), // Expanded
            const SizedBox(height: 7),
            Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white, fontSize: 12, height: 1.3),
            ),
            if (movie.genres?.isNotEmpty == true) ...[
              const SizedBox(height: 5),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35)),
                ),
                child: Text(
                  'Hot Tháng Này Top.5 ›',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _fmt(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }
}

// ── Gợi Ý card (right) ───────────────────────────────────────────────────────

class _GoiYCard extends StatelessWidget {
  final List<Movie> movies;
  final void Function(Movie) onTap;

  const _GoiYCard({required this.movies, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1108),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_fire_department,
                    color: AppColors.primary, size: 15),
                const SizedBox(width: 4),
                Text(
                  'Gợi Ý',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.local_fire_department,
                    color: AppColors.primary, size: 15),
              ],
            ),
          ),
          ...movies.asMap().entries.map((e) => _GoiYItem(
                rank: e.key + 1,
                movie: e.value,
                isLast: e.key == movies.length - 1,
                onTap: () => onTap(e.value),
              )),
          GestureDetector(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Khám Phá Thêm',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 11),
                  ),
                  Icon(Icons.chevron_right,
                      color: AppColors.textSecondary, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoiYItem extends StatelessWidget {
  final int rank;
  final Movie movie;
  final bool isLast;
  final VoidCallback onTap;

  const _GoiYItem({
    required this.rank,
    required this.movie,
    required this.isLast,
    required this.onTap,
  });

  String _fmt(int? v) {
    if (v == null) return '';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return '$v';
  }

  @override
  Widget build(BuildContext context) {
    final viewStr = _fmt(movie.viewCount);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: isLast
            ? null
            : const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.white10)),
              ),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              child: Text(
                '$rank',
                style: TextStyle(
                  color: rank <= 3 ? AppColors.primary : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: CachedNetworkImage(
                imageUrl: movie.imageUrl,
                width: 34,
                height: 46,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                    width: 34, height: 46, color: AppColors.surfaceVariant),
                errorWidget: (_, _, _) => Container(
                    width: 34, height: 46, color: AppColors.surfaceVariant),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 11, height: 1.3),
                  ),
                  if (viewStr.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.local_fire_department,
                            color: AppColors.primary, size: 11),
                        const SizedBox(width: 2),
                        Text(
                          viewStr,
                          style: TextStyle(
                              color: AppColors.primary, fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
