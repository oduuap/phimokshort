import 'package:flutter/material.dart';
import 'package:okshort/core/models/movie.dart';
import 'package:okshort/core/theme/app_colors.dart';

class MovieInfoSection extends StatefulWidget {
  final MovieDetail movie;

  const MovieInfoSection({super.key, required this.movie});

  @override
  State<MovieInfoSection> createState() => _MovieInfoSectionState();
}

class _MovieInfoSectionState extends State<MovieInfoSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            movie.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (movie.originalTitle != null &&
              movie.originalTitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              movie.originalTitle!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],

          const SizedBox(height: 10),

          // Meta row
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (movie.releaseYear != null)
                _MetaChip(label: '${movie.releaseYear}'),
              if (movie.duration != null)
                _MetaChip(label: '${movie.duration} phút'),
              if (movie.rating != null)
                _MetaChip(
                  label: '⭐ ${movie.rating!.toStringAsFixed(1)}',
                  highlighted: true,
                ),
              if (movie.viewCount != null)
                _MetaChip(label: '${_formatViews(movie.viewCount!)} lượt xem'),
            ],
          ),

          if (movie.genres?.isNotEmpty == true) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: movie.genres!.map((g) => _GenreTag(label: g)).toList(),
            ),
          ],

          if (movie.description?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedCrossFade(
                    firstChild: Text(
                      movie.description!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    secondChild: Text(
                      movie.description!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    crossFadeState: _expanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 200),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _expanded ? 'Thu gọn ▲' : 'Xem thêm ▼',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (movie.directors?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            _InfoRow(label: 'Đạo diễn', value: movie.directors!.join(', ')),
          ],

          if (movie.actors?.isNotEmpty == true) ...[
            const SizedBox(height: 6),
            _InfoRow(label: 'Diễn viên', value: movie.actors!.join(', ')),
          ],

          if (movie.countries?.isNotEmpty == true) ...[
            const SizedBox(height: 6),
            _InfoRow(label: 'Quốc gia', value: movie.countries!.join(', ')),
          ],
        ],
      ),
    );
  }

  String _formatViews(int views) {
    if (views >= 1000000) return '${(views / 1000000).toStringAsFixed(1)}M';
    if (views >= 1000) return '${(views / 1000).toStringAsFixed(0)}K';
    return '$views';
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final bool highlighted;

  const _MetaChip({required this.label, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.primary.withValues(alpha: 0.15)
            : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: highlighted ? AppColors.primary : AppColors.textSecondary,
          fontSize: 12,
          fontWeight: highlighted ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
  }
}

class _GenreTag extends StatelessWidget {
  final String label;
  const _GenreTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.surfaceVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
