import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okshort/core/services/recently_watched_service.dart';
import 'package:okshort/core/theme/app_colors.dart';
import 'package:okshort/features/home/bloc/home_bloc.dart';
import 'package:okshort/features/home/widgets/movie_card.dart';
import 'package:okshort/features/home/widgets/recently_watched_section.dart';
import 'package:okshort/features/home/widgets/reward_icons.dart';
import 'package:okshort/features/home/widgets/you_might_like_section.dart';
import 'package:okshort/features/movie_detail/pages/movie_detail_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onSearchTap;
  final VoidCallback? onRecentlyWatchedChanged;

  const HomePage({super.key, this.onSearchTap, this.onRecentlyWatchedChanged});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final _scrollController = ScrollController();
  late final TabController _tabController;

  List<RecentlyWatchedEntry> _recentlyWatched = [];

  static const _tabs = ['Đề Xuất', 'Xếp Hạng', 'MỚI', 'VIP'];

  static const _tabFilter = [
    (0, false),
    (2, false),
    (0, false),
    (0, false),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    context.read<HomeBloc>().add(const LoadMoviesEvent());
    _scrollController.addListener(_onScroll);
    _loadRecentlyWatched();

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      final i = _tabController.index;
      final (sortBy, isAsc) = _tabFilter[i];
      context.read<HomeBloc>().add(
            FilterChangedEvent(
              genre: null,
              country: null,
              year: null,
              sortBy: sortBy,
              isAsc: isAsc,
            ),
          );
    });
  }

  Future<void> _loadRecentlyWatched() async {
    final list = await RecentlyWatchedService.loadAll();
    if (mounted) setState(() => _recentlyWatched = list);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      context.read<HomeBloc>().add(const LoadMoreMoviesEvent());
    }
  }

  Future<void> _openMovie(String slug, {int initialEpisodeIndex = 0}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MovieDetailPage(
          slug: slug,
          initialEpisodeIndex: initialEpisodeIndex,
        ),
      ),
    );
    _loadRecentlyWatched();
    widget.onRecentlyWatchedChanged?.call();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            _buildTabs(),
            Expanded(
              child: BlocBuilder<HomeBloc, HomeState>(
                builder: (context, state) {
                  if (state.isLoading) return _buildSkeleton();
                  if (state.status == HomeStatus.failure) {
                    return _buildError(state.error, context);
                  }
                  if (state.movies.isEmpty) return _buildEmpty();
                  return _buildScrollView(state);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Search bar ──────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: widget.onSearchTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: AppColors.textSecondary, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tìm kiếm phim...',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const RewardIcons(),
        ],
      ),
    );
  }

  // ── Tabs ────────────────────────────────────────────────────────────────────

  Widget _buildTabs() {
    return TabBar(
      controller: _tabController,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      indicatorColor: AppColors.primary,
      indicatorWeight: 2.5,
      labelColor: Colors.white,
      unselectedLabelColor: AppColors.textSecondary,
      labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      unselectedLabelStyle:
          const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      dividerColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      tabs: const [
        Tab(text: 'Đề Xuất'),
        Tab(text: 'Xếp Hạng'),
        Tab(
          child: Text(
            'MỚI 🔥',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              color: Colors.redAccent,
            ),
          ),
        ),
        Tab(
          child: Text(
            '👑 VIP',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              color: Color(0xFFFFD700),
            ),
          ),
        ),
      ],
    );
  }

  // ── Main scroll view ────────────────────────────────────────────────────────

  Widget _buildScrollView(HomeState state) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        // ── Movie grid ──
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final movie = state.movies[index];
                return MovieCard(
                  movie: movie,
                  onTap: () => _openMovie(movie.slug),
                );
              },
              childCount: state.movies.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.48,
              crossAxisSpacing: 8,
              mainAxisSpacing: 12,
            ),
          ),
        ),

        // ── Load more indicator ──
        if (state.isLoadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              ),
            ),
          ),

        // ── Đã xem gần đây ──
        if (_recentlyWatched.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: RecentlyWatchedSection(
                entries: _recentlyWatched,
                onTap: (entry) => _openMovie(
                  entry.slug,
                  initialEpisodeIndex: entry.episodeIndex,
                ),
              ),
            ),
          ),

        // ── Bạn có thể thích ──
        if (state.movies.length >= 5)
          SliverToBoxAdapter(
            child: YouMightLikeSection(
              topSpacing: _recentlyWatched.isEmpty ? 20.0 : 0.0,
              movies: state.movies.take(5).toList(),
              onTap: (movie) => _openMovie(movie.slug),
            ),
          ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  // ── States ──────────────────────────────────────────────────────────────────

  Widget _buildSkeleton() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.48,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
      ),
      itemCount: 12,
      itemBuilder: (context, index) => const MovieCardSkeleton(),
    );
  }

  Widget _buildError(String? error, BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline,
              color: AppColors.textSecondary, size: 48),
          const SizedBox(height: 12),
          Text(
            error ?? 'Có lỗi xảy ra',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () =>
                context.read<HomeBloc>().add(const LoadMoviesEvent()),
            child: const Text('Thử lại',
                style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.movie_filter_outlined,
              color: AppColors.textSecondary, size: 48),
          SizedBox(height: 12),
          Text('Không có phim nào',
              style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

// Keep for backward compat — the mini-bar is now replaced by the inline section.
// ignore: unused_element
class _RecentlyWatchedBar extends StatelessWidget {
  final RecentlyWatchedEntry entry;
  final VoidCallback onPlay;
  final VoidCallback onDismiss;

  const _RecentlyWatchedBar({
    required this.entry,
    required this.onPlay,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final epLabel =
        'Tập ${entry.episodeIndex + 1}${entry.totalEpisodes > 0 ? ' / ${entry.totalEpisodes}bộ' : ''}';

    return GestureDetector(
      onTap: onPlay,
      child: Container(
        height: 72,
        decoration: const BoxDecoration(
          color: Color(0xEE1A1A1A),
          border: Border(top: BorderSide(color: Color(0xFF2A2A2A))),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: CachedNetworkImage(
                imageUrl: entry.imageUrl,
                width: 44,
                height: 56,
                fit: BoxFit.cover,
                placeholder: (ctx, url) =>
                    Container(color: AppColors.surfaceVariant),
                errorWidget: (ctx, url, err) => Container(
                  color: AppColors.surfaceVariant,
                  child: const Icon(Icons.movie_outlined,
                      color: AppColors.textSecondary, size: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    epLabel,
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onPlay,
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.play_arrow,
                    color: Colors.black, size: 26),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onDismiss,
              child: const Icon(Icons.close,
                  color: AppColors.textSecondary, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
