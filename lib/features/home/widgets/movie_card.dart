import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:okshort/core/models/movie.dart';
import 'package:okshort/core/theme/app_colors.dart';

// Fixed heights for the text area below the poster — keeps all cards uniform.
const double _kTitleHeight = 32.0; // 2 lines × ~16px, but capped
const double _kGenreHeight = 18.0;
const double _kGap1 = 5.0;
const double _kGap2 = 4.0;
// ignore: unused_element
const double _kBottomAreaHeight = _kGap1 + _kTitleHeight + _kGap2 + _kGenreHeight;

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const MovieCard({super.key, required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Poster (fills remaining space above fixed text area) ──
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: movie.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (ctx, url) => Container(color: AppColors.surfaceVariant),
                    errorWidget: (ctx, url, err) => Container(
                      color: AppColors.surfaceVariant,
                      child: const Icon(
                        Icons.movie_outlined,
                        color: AppColors.textSecondary,
                        size: 32,
                      ),
                    ),
                  ),

                  // Bottom gradient + view count
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(6, 20, 6, 5),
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
                                const Icon(Icons.play_arrow, color: Colors.white, size: 12),
                                const SizedBox(width: 2),
                                Text(
                                  _formatViews(movie.viewCount!),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  // New badge (top-left)
                  if (movie.isHot)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'New',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Fixed-height text area ──────────────────────────────────
          const SizedBox(height: _kGap1),

          // Title — always 2 lines tall (fixed), ellipsis if too long
          SizedBox(
            height: _kTitleHeight,
            child: Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),

          // Genre tag — fixed height slot (empty box if no genre)
          const SizedBox(height: _kGap2),
          SizedBox(
            height: _kGenreHeight,
            child: movie.genres?.isNotEmpty == true
                ? _GenreTag(label: movie.genres!.first)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _formatViews(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return '$v';
  }
}

class _GenreTag extends StatelessWidget {
  final String label;
  const _GenreTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
      ),
    );
  }
}

class MovieCardSkeleton extends StatelessWidget {
  const MovieCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(color: AppColors.surfaceVariant),
          ),
        ),
        const SizedBox(height: _kGap1),
        SizedBox(
          height: _kTitleHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                height: 12,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                height: 12,
                width: 80,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: _kGap2),
        SizedBox(
          height: _kGenreHeight,
          child: Container(
            width: 60,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ],
    );
  }
}
