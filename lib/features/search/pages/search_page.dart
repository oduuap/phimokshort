import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okshort/core/api/api_client.dart';
import 'package:okshort/core/models/movie.dart';
import 'package:okshort/core/theme/app_colors.dart';
import 'package:okshort/features/movie_detail/pages/movie_detail_page.dart';
import 'package:okshort/features/search/bloc/search_bloc.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => SearchBloc(ctx.read<ApiClient>()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _SearchBar(controller: _controller, focus: _focus),
            Expanded(
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) => switch (state.status) {
                  SearchStatus.idle => _buildIdle(),
                  SearchStatus.loading => _buildLoading(),
                  SearchStatus.success when state.isEmpty => _buildEmpty(
                    state.query,
                  ),
                  SearchStatus.success => _buildResults(context, state.results),
                  SearchStatus.failure => _buildError(state.error),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdle() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search, color: AppColors.textSecondary, size: 56),
          SizedBox(height: 12),
          Text(
            'Nhập tên phim để tìm kiếm',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
        strokeWidth: 2,
      ),
    );
  }

  Widget _buildEmpty(String query) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.movie_filter_outlined,
            color: AppColors.textSecondary,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            'Không tìm thấy "$query"',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context, List<Movie> results) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.52,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
      ),
      itemCount: results.length,
      itemBuilder: (context, i) {
        final movie = results[i];
        return _SearchResultCard(movie: movie);
      },
    );
  }

  Widget _buildError(String? error) {
    return Center(
      child: Text(
        error ?? 'Có lỗi xảy ra',
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focus;

  const _SearchBar({required this.controller, required this.focus});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      color: AppColors.background,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: controller,
                focusNode: focus,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: const InputDecoration(
                  hintText: 'Tìm kiếm phim...',
                  hintStyle: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                onChanged: (val) => context.read<SearchBloc>().add(
                  SearchQueryChangedEvent(val),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () {
              controller.clear();
              context.read<SearchBloc>().add(const ClearSearchEvent());
              Navigator.pop(context);
            },
            child: const Text(
              'Huỷ',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  final Movie movie;

  const _SearchResultCard({required this.movie});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MovieDetailPage(slug: movie.slug)),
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
                    imageUrl: movie.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (ctx, url) =>
                        Container(color: AppColors.surfaceVariant),
                    errorWidget: (ctx, url, err) => Container(
                      color: AppColors.surfaceVariant,
                      child: const Icon(
                        Icons.movie,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (movie.isHot)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.3,
            ),
          ),
          if (movie.episodeLabel.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              movie.episodeLabel,
              style: const TextStyle(color: AppColors.primary, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}
