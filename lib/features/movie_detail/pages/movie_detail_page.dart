import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:okshort/core/api/api_client.dart';
import 'package:okshort/core/models/movie.dart';
import 'package:okshort/core/services/recently_watched_service.dart';
import 'package:okshort/core/theme/app_colors.dart';
import 'package:okshort/core/models/liked_movie_entry.dart';
import 'package:okshort/features/auth/bloc/auth_bloc.dart';
import 'package:okshort/features/auth/pages/login_page.dart';
import 'package:okshort/features/watchlist/cubit/watchlist_cubit.dart';
import 'package:okshort/features/movie_detail/bloc/movie_detail_bloc.dart';
import 'package:okshort/features/movie_detail/widgets/video_player_widget.dart';

class MovieDetailPage extends StatelessWidget {
  final String slug;
  final int initialEpisodeIndex;

  const MovieDetailPage({
    super.key,
    required this.slug,
    this.initialEpisodeIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => MovieDetailBloc(ctx.read<ApiClient>())
        ..add(LoadMovieDetailEvent(
          slug,
          initialEpisodeIndex: initialEpisodeIndex,
        )),
      child: const _PlayerView(),
    );
  }
}

// ─── Root view ────────────────────────────────────────────────────────────────

class _PlayerView extends StatelessWidget {
  const _PlayerView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocBuilder<MovieDetailBloc, MovieDetailState>(
          builder: (context, state) => switch (state.status) {
            MovieDetailStatus.initial ||
            MovieDetailStatus.loading => const _LoadingView(),
            MovieDetailStatus.failure => _ErrorView(error: state.error),
            MovieDetailStatus.success => _EpisodePageView(state: state),
          },
        ),
      ),
    );
  }
}

// ─── Loading ──────────────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const ColoredBox(color: Colors.black),
        const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2,
          ),
        ),
        _backButton(context),
      ],
    );
  }
}

// ─── Error ────────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String? error;
  const _ErrorView({this.error});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const ColoredBox(color: Colors.black),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.textSecondary,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                error ?? 'Không tải được phim',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Quay lại',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        _backButton(context),
      ],
    );
  }
}

// ─── Episode PageView (swipe vertical) ───────────────────────────────────────

class _EpisodePageView extends StatefulWidget {
  final MovieDetailState state;
  const _EpisodePageView({required this.state});

  @override
  State<_EpisodePageView> createState() => _EpisodePageViewState();
}

class _EpisodePageViewState extends State<_EpisodePageView> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.state.selectedEpisodeIndex,
    );
    // BlocListener doesn't fire for the initial state, so save immediately
    // when the episode page is first presented.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _saveWatching(widget.state);
    });
  }

  void _saveWatching(MovieDetailState state) {
    final movie = state.movie;
    if (movie == null || state.episodes.isEmpty) return;
    RecentlyWatchedService.save(
      RecentlyWatchedEntry(
        slug: movie.slug,
        title: movie.title,
        imageUrl: movie.imageUrl,
        episodeIndex: state.selectedEpisodeIndex,
        totalEpisodes: state.episodes.length,
      ),
    );
  }

  @override
  void didUpdateWidget(_EpisodePageView old) {
    super.didUpdateWidget(old);
    // Sync page when BLoC changes episode (e.g. from episode list)
    final newIdx = widget.state.selectedEpisodeIndex;
    if (old.state.selectedEpisodeIndex != newIdx &&
        _pageController.hasClients &&
        _pageController.page?.round() != newIdx) {
      _pageController.animateToPage(
        newIdx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final episodes = state.episodes;

    if (episodes.isEmpty) {
      return _NoEpisodePage(state: state);
    }

    return BlocListener<MovieDetailBloc, MovieDetailState>(
      listenWhen: (prev, curr) =>
          curr.status == MovieDetailStatus.success &&
          (prev.selectedEpisodeIndex != curr.selectedEpisodeIndex ||
              prev.status != MovieDetailStatus.success),
      listener: (context, state) => _saveWatching(state),
      child: PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: episodes.length,
      onPageChanged: (i) =>
          context.read<MovieDetailBloc>().add(SelectEpisodeEvent(i)),
      itemBuilder: (context, i) {
        final ep = episodes[i];
        final movie = state.movie!;
        return _EpisodePage(
          key: ValueKey(ep.id),
          episode: ep,
          movie: movie,
          episodeIndex: i,
          totalEpisodes: episodes.length,
          state: state,
          onNextEpisode: i < episodes.length - 1
              ? () => _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                )
              : null,
          onPrevEpisode: i > 0
              ? () => _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                )
              : null,
        );
      },
      ),
    );
  }
}

// ─── No episode fallback ──────────────────────────────────────────────────────

class _NoEpisodePage extends StatelessWidget {
  final MovieDetailState state;
  const _NoEpisodePage({required this.state});

  @override
  Widget build(BuildContext context) {
    final movie = state.movie!;
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(imageUrl: movie.imageUrl, fit: BoxFit.cover),
        Container(color: Colors.black54),
        const Center(
          child: Text(
            'Chưa có tập phim',
            style: TextStyle(color: Colors.white),
          ),
        ),
        _backButton(context),
      ],
    );
  }
}

// ─── Single episode page ──────────────────────────────────────────────────────

class _EpisodePage extends StatefulWidget {
  final Episode episode;
  final MovieDetail movie;
  final int episodeIndex;
  final int totalEpisodes;
  final MovieDetailState state;
  final VoidCallback? onNextEpisode;
  final VoidCallback? onPrevEpisode;

  const _EpisodePage({
    super.key,
    required this.episode,
    required this.movie,
    required this.episodeIndex,
    required this.totalEpisodes,
    required this.state,
    this.onNextEpisode,
    this.onPrevEpisode,
  });

  @override
  State<_EpisodePage> createState() => _EpisodePageState();
}

class _EpisodePageState extends State<_EpisodePage> {
  bool _showOverlay = true;
  VideoPlayerController? _videoController;

  void _showUI() => setState(() => _showOverlay = true);
  void _hideUI() => setState(() => _showOverlay = false);

  void _onControllerReady(VideoPlayerController? ctrl) {
    setState(() => _videoController = ctrl);
  }

  void _togglePlay() {
    final ctrl = _videoController;
    if (ctrl == null) return;
    setState(() {
      ctrl.value.isPlaying ? ctrl.pause() : ctrl.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Full screen video ──
        VideoPlayerWidget(
          episode: widget.episode,
          onVideoEnd: widget.onNextEpisode,
          onControllerReady: _onControllerReady,
        ),

        // ── Overlays (fade out on tap, fade in on tap when hidden) ──
        AnimatedOpacity(
          opacity: _showOverlay ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: IgnorePointer(
            ignoring: !_showOverlay,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Gradients
                const _TopGradient(),
                const _BottomGradient(),

                // Tap empty area → hide overlay
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _hideUI,
                  ),
                ),

                // Center play/pause button
                if (_videoController != null)
                  Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _togglePlay,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: ValueListenableBuilder<VideoPlayerValue>(
                          valueListenable: _videoController!,
                          builder: (_, value, child) => Icon(
                            value.isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Top bar
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _TopBar(
                    title: widget.movie.title,
                    episodeIndex: widget.episodeIndex,
                    totalEpisodes: widget.totalEpisodes,
                  ),
                ),

                // Right actions
                Positioned(
                  right: 12,
                  bottom: 160,
                  child: _RightActions(
                    movie: widget.movie,
                    state: widget.state,
                  ),
                ),

                // Bottom info
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 80,
                  child: _BottomInfo(
                    movie: widget.movie,
                    episode: widget.episode,
                    episodeIndex: widget.episodeIndex,
                  ),
                ),

                // Seek bar + bottom controls
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _BottomControls(videoController: _videoController),
                ),
              ],
            ),
          ),
        ),

        // ── Invisible tap-catcher when overlay is hidden → restore UI ──
        if (!_showOverlay)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showUI,
            ),
          ),
      ],
    );
  }
}

// ─── Gradients ────────────────────────────────────────────────────────────────

class _TopGradient extends StatelessWidget {
  const _TopGradient();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 120,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black54, Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class _BottomGradient extends StatelessWidget {
  const _BottomGradient();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: 280,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black87, Colors.transparent],
          ),
        ),
      ),
    );
  }
}

// ─── Top bar ──────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final String title;
  final int episodeIndex;
  final int totalEpisodes;

  const _TopBar({
    required this.title,
    required this.episodeIndex,
    required this.totalEpisodes,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            // Back button
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
              padding: EdgeInsets.zero,
            ),
            // Movie title (truncates) + episode number (never truncated)
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                      ),
                    ),
                  ),
                  // Episode label — fixed width, never truncated
                  Text(
                    '  Tập ${episodeIndex + 1}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            // Close
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

// ─── Right action bar ─────────────────────────────────────────────────────────

class _RightActions extends StatefulWidget {
  final MovieDetail movie;
  final MovieDetailState state;

  const _RightActions({required this.movie, required this.state});

  @override
  State<_RightActions> createState() => _RightActionsState();
}

class _RightActionsState extends State<_RightActions> {
  late bool _liked;
  bool _likeLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialise from the watchlist cubit so the star shows correctly on open
    _liked = context.read<WatchlistCubit>().isLiked(widget.movie.slug);
  }

  Future<void> _toggleLike() async {
    // Capture all context-dependent refs before any async gap
    final authBloc = context.read<AuthBloc>();
    final api = context.read<ApiClient>();
    final watchlist = context.read<WatchlistCubit>();
    final authState = authBloc.state;

    // Gate behind auth
    if (!authState.isAuthenticated) {
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: authBloc,
            child: const LoginPage(),
          ),
        ),
      );
      if (result != true) return;
    }

    if (_likeLoading) return;
    setState(() => _likeLoading = true);

    final wasLiked = _liked;
    bool success;
    if (wasLiked) {
      success = await api.unlikeMovie(widget.movie.slug);
    } else {
      success = await api.likeMovie(widget.movie.slug);
    }

    if (!mounted) return;
    if (success) {
      if (wasLiked) {
        await watchlist.removeMovie(widget.movie.slug);
      } else {
        final epCount = widget.state.episodes.length;
        await watchlist.addMovie(
          LikedMovieEntry(
            slug: widget.movie.slug,
            title: widget.movie.title,
            imageUrl: widget.movie.imageUrl,
            episodeLabel: epCount > 0 ? '$epCount tập' : '',
            isHot: widget.movie.isHot,
          ),
        );
      }
      setState(() => _liked = !wasLiked);
    }
    if (mounted) setState(() => _likeLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Poster avatar
        ClipOval(
          child: CachedNetworkImage(
            imageUrl: widget.movie.imageUrl,
            width: 52,
            height: 52,
            fit: BoxFit.cover,
            placeholder: (context2, i) => Container(
              width: 52,
              height: 52,
              color: AppColors.surfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Favourite / like
        GestureDetector(
          onTap: _toggleLike,
          child: _likeLoading
              ? const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2,
                  ),
                )
              : _ActionBtn(
                  icon: _liked ? Icons.star : Icons.star_border,
                  label: _formatViews(widget.movie.viewCount),
                  color: _liked ? AppColors.primary : Colors.white,
                ),
        ),
        const SizedBox(height: 20),

        // Chọn tập
        GestureDetector(
          onTap: () => _showEpisodeSheet(context, widget.state),
          child: const _ActionBtn(
            icon: Icons.layers_outlined,
            label: 'Chọn tập',
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 20),

        // Chia sẻ
        const _ActionBtn(
          icon: Icons.reply,
          label: 'Chia sẻ',
          color: Colors.white,
        ),
      ],
    );
  }

  String _formatViews(int? v) {
    if (v == null) return '0';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return '$v';
  }

  void _showEpisodeSheet(BuildContext context, MovieDetailState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<MovieDetailBloc>(),
        child: _EpisodeSheet(state: state),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            shadows: const [Shadow(blurRadius: 4, color: Colors.black)],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ─── Episode bottom sheet ─────────────────────────────────────────────────────

class _EpisodeSheet extends StatelessWidget {
  final MovieDetailState state;
  const _EpisodeSheet({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              const Text(
                'Chọn tập',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${state.episodes.length} tập',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              childAspectRatio: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: state.episodes.length,
            itemBuilder: (context, i) {
              final isSelected = i == state.selectedEpisodeIndex;
              return GestureDetector(
                onTap: () {
                  context.read<MovieDetailBloc>().add(SelectEpisodeEvent(i));
                  Navigator.pop(context);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
      ],
    );
  }
}

// ─── Bottom info ──────────────────────────────────────────────────────────────

class _BottomInfo extends StatefulWidget {
  final MovieDetail movie;
  final Episode episode;
  final int episodeIndex;

  const _BottomInfo({
    required this.movie,
    required this.episode,
    required this.episodeIndex,
  });

  @override
  State<_BottomInfo> createState() => _BottomInfoState();
}

class _BottomInfoState extends State<_BottomInfo> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;

    final safeBottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 8, safeBottom + 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title + episode number (always show Tập N, not raw API title)
          Text(
            '${movie.title}   Tập ${widget.episodeIndex + 1}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              shadows: [Shadow(blurRadius: 4, color: Colors.black)],
            ),
          ),
          const SizedBox(height: 6),

          // Genre tag
          if (movie.genres?.isNotEmpty == true)
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      movie.genres!.first,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 14,
                    ),
                  ],
                ),
              ),
            ),

          // Description (HTML stripped)
          if (movie.cleanDescription?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                  ),
                  children: [
                    TextSpan(
                      text: _expanded
                          ? movie.cleanDescription!
                          : _truncate(movie.cleanDescription!),
                    ),
                    if (!_expanded && movie.cleanDescription!.length > 60)
                      const TextSpan(
                        text: ' Thêm',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _truncate(String s) => s.length > 60 ? '${s.substring(0, 60)}...' : s;
}

// ─── Bottom controls bar ──────────────────────────────────────────────────────

class _BottomControls extends StatelessWidget {
  final VideoPlayerController? videoController;

  const _BottomControls({this.videoController});

  @override
  Widget build(BuildContext context) {
    final ctrl = videoController;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Seek bar (custom Slider — works on iOS & Android) ────────────────
        if (ctrl != null && ctrl.value.isInitialized)
          _SeekBar(controller: ctrl),

        // ── Action buttons ───────────────────────────────────────────────────
        Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, safeBottom + 8),
          child: Row(
            children: [
              _ControlBtn(icon: Icons.download_outlined, label: 'Tải xuống'),
              const Spacer(),
              _SpeedBtn(),
              const Spacer(),
              _QualityBtn(),
              const Spacer(),
              _ControlBtn(
                  icon: Icons.picture_in_picture_alt_outlined, label: ''),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Custom seek bar ──────────────────────────────────────────────────────────
//
// Replaces VideoProgressIndicator + outer GestureDetector(onTap: () {}) which
// caused a gesture-arena conflict on iOS: the TapGestureRecognizer held the
// gesture long enough to starve the inner HorizontalDragGestureRecognizer.
// Flutter's Slider handles horizontal drags natively on both platforms.

class _SeekBar extends StatefulWidget {
  final VideoPlayerController controller;
  const _SeekBar({required this.controller});

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  bool _dragging = false;
  double _dragValue = 0;
  bool _wasPlaying = false;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: widget.controller,
      builder: (context, value, _) {
        final duration = value.duration.inMilliseconds.toDouble();
        if (duration <= 0) return const SizedBox(height: 28);

        final position = _dragging
            ? _dragValue
            : value.position.inMilliseconds.toDouble().clamp(0.0, duration);

        return SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: Colors.white24,
            thumbColor: AppColors.primary,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
            overlayShape: SliderComponentShape.noOverlay,
            trackHeight: 2.5,
          ),
          child: SizedBox(
            height: 28,
            child: Slider(
              value: position,
              min: 0,
              max: duration,
              onChangeStart: (v) {
                _wasPlaying = widget.controller.value.isPlaying;
                if (_wasPlaying) widget.controller.pause();
                setState(() {
                  _dragging = true;
                  _dragValue = v;
                });
              },
              onChanged: (v) => setState(() => _dragValue = v),
              onChangeEnd: (v) {
                widget.controller.seekTo(Duration(milliseconds: v.round()));
                if (_wasPlaying) widget.controller.play();
                setState(() => _dragging = false);
              },
            ),
          ),
        );
      },
    );
  }
}

class _ControlBtn extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ControlBtn({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 22),
        if (label.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ],
    );
  }
}

class _SpeedBtn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white38),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        '1.0x',
        style: TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _QualityBtn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white38),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        '720p',
        style: TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─── Helper ───────────────────────────────────────────────────────────────────

Widget _backButton(BuildContext context) {
  return Positioned(
    top: MediaQuery.of(context).padding.top + 8,
    left: 8,
    child: IconButton(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
    ),
  );
}
