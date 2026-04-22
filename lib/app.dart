import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okshort/core/api/api_client.dart';
import 'package:okshort/core/models/liked_movie_entry.dart';
import 'package:okshort/core/services/recently_watched_service.dart';
import 'package:okshort/core/widgets/no_internet_banner.dart';
import 'package:okshort/core/theme/app_colors.dart';
import 'package:okshort/core/theme/app_theme.dart';
import 'package:okshort/features/auth/bloc/auth_bloc.dart';
import 'package:okshort/features/auth/bloc/auth_event.dart';
import 'package:okshort/features/auth/bloc/auth_state.dart';
import 'package:okshort/features/auth/pages/login_page.dart';
import 'package:okshort/features/auth/pages/register_page.dart';
import 'package:okshort/features/home/bloc/home_bloc.dart';
import 'package:okshort/features/home/pages/home_page.dart';
import 'package:okshort/features/legal/pages/privacy_policy_page.dart';
import 'package:okshort/features/legal/pages/terms_page.dart';
import 'package:okshort/features/legal/widgets/eula_dialog.dart';
import 'package:okshort/features/movie_detail/pages/movie_detail_page.dart';
import 'package:okshort/features/profile/pages/favorites_page.dart';
import 'package:okshort/features/profile/pages/watch_history_page.dart';
import 'package:okshort/features/search/pages/search_page.dart';
import 'package:okshort/features/watchlist/cubit/watchlist_cubit.dart';

class ShortMaxApp extends StatelessWidget {
  final ApiClient apiClient;

  const ShortMaxApp({super.key, required this.apiClient});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: apiClient),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (ctx) =>
                AuthBloc(ctx.read<ApiClient>())..add(const CheckAuthEvent()),
          ),
          BlocProvider(
            create: (_) => WatchlistCubit()..load(),
          ),
        ],
        child: NoInternetBanner(
          child: MaterialApp(
            title: 'ShortMax',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark,
            home: const _MainShell(),
          ),
        ),
      ),
    );
  }
}

// ── Main shell with 5-tab bottom nav ────────────────────────────────────────

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _currentIndex = 0;
  RecentlyWatchedEntry? _lastWatched;

  @override
  void initState() {
    super.initState();
    _loadLastWatched();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showEulaIfNeeded(context);
    });
  }

  Future<void> _loadLastWatched() async {
    final entry = await RecentlyWatchedService.load();
    if (mounted) setState(() => _lastWatched = entry);
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchPage()),
    );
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
    _loadLastWatched();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => HomeBloc(ctx.read<ApiClient>()),
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            HomePage(
              onSearchTap: _openSearch,
              onRecentlyWatchedChanged: _loadLastWatched,
            ),
            const _ShortFilmTab(),
            const _RewardTab(),
            const _WatchlistTab(),
            const _ProfileTab(),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_lastWatched != null)
              _RecentlyWatchedMiniBar(
                entry: _lastWatched!,
                onPlay: () => _openMovie(
                  _lastWatched!.slug,
                  initialEpisodeIndex: _lastWatched!.episodeIndex,
                ),
                onDismiss: () async {
                  await RecentlyWatchedService.remove(_lastWatched!.slug);
                  _loadLastWatched();
                },
              ),
            _BottomNav(
              currentIndex: _currentIndex,
              onTap: (i) => setState(() => _currentIndex = i),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Recently watched mini-bar ────────────────────────────────────────────────

class _RecentlyWatchedMiniBar extends StatelessWidget {
  final RecentlyWatchedEntry entry;
  final VoidCallback onPlay;
  final VoidCallback onDismiss;

  const _RecentlyWatchedMiniBar({
    required this.entry,
    required this.onPlay,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPlay,
      child: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          border: Border(
            top: BorderSide(color: Color(0xFF2A2A2A)),
            bottom: BorderSide(color: Color(0xFF2A2A2A)),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: CachedNetworkImage(
                imageUrl: entry.imageUrl,
                width: 40,
                height: 50,
                fit: BoxFit.cover,
                placeholder: (ctx, url) =>
                    Container(color: AppColors.surfaceVariant),
                errorWidget: (ctx, url, err) => Container(
                  color: AppColors.surfaceVariant,
                  child: const Icon(Icons.movie_outlined,
                      color: AppColors.textSecondary, size: 18),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Title + episode label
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
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.episodeLabel,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  // Progress bar
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: entry.progress,
                      backgroundColor: AppColors.surfaceVariant,
                      color: AppColors.primary,
                      minHeight: 2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Play button
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPlay,
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow, color: Colors.black, size: 22),
              ),
            ),
            const SizedBox(width: 8),
            // Dismiss button
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDismiss,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.close, color: AppColors.textSecondary, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bottom navigation bar ────────────────────────────────────────────────────

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      backgroundColor: const Color(0xFF111111),
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.explore_outlined),
          activeIcon: Icon(Icons.explore),
          label: 'Phát hiện',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.play_circle_outline),
          activeIcon: Icon(Icons.play_circle),
          label: 'Phim ngắn',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.card_giftcard_outlined),
          activeIcon: Icon(Icons.card_giftcard),
          label: 'Thưởng',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bookmark_border),
          activeIcon: Icon(Icons.bookmark),
          label: 'Danh sách',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Của tôi',
        ),
      ],
    );
  }
}

// ── Tab placeholders ─────────────────────────────────────────────────────────

/// Phim ngắn – TikTok-style vertical short film feed (placeholder)
class _ShortFilmTab extends StatelessWidget {
  const _ShortFilmTab();

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderScreen(
      icon: Icons.play_circle_outline,
      label: 'Phim Ngắn',
      sublabel: 'Tính năng đang phát triển',
    );
  }
}

/// Thưởng – rewards / coins (placeholder)
class _RewardTab extends StatelessWidget {
  const _RewardTab();

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderScreen(
      icon: Icons.card_giftcard_outlined,
      label: 'Thưởng',
      sublabel: 'Tính năng đang phát triển',
    );
  }
}

/// Danh sách – liked / saved movies
class _WatchlistTab extends StatelessWidget {
  const _WatchlistTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Text(
                'Danh Sách',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            // Content
            Expanded(
              child: BlocBuilder<WatchlistCubit, List<LikedMovieEntry>>(
                builder: (context, movies) {
                  if (movies.isEmpty) return _buildEmpty();
                  return _buildGrid(context, movies);
                },
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.62,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
      ),
      itemCount: movies.length,
      itemBuilder: (context, i) => _WatchlistCard(entry: movies[i]),
    );
  }
}

// ── Profile tab ──────────────────────────────────────────────────────────────

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState.isAuthenticated && authState.userInfo != null) {
          return _LoggedInProfile(authState: authState);
        }
        return const _GuestProfile();
      },
    );
  }
}

// ── Guest profile ────────────────────────────────────────────────────────────

class _GuestProfile extends StatelessWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(context),
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 24),
                _buildAuthButtons(context),
                const SizedBox(height: 32),
                _buildMenuSection(
                  'Cài đặt',
                  _settingsMenuItems(context),
                ),
                _buildMenuSection(
                  'Pháp lý',
                  _legalMenuItems(context),
                ),
                const SizedBox(height: 40),
                _buildVersionInfo(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: false,
      backgroundColor: AppColors.background,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: _GuestHeaderBanner(),
      ),
    );
  }

  Widget _buildAuthButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => _openLogin(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Đăng Nhập',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: () => _openRegister(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: AppColors.surfaceVariant),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Tạo Tài Khoản',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<AuthBloc>(),
          child: const LoginPage(),
        ),
      ),
    );
  }

  void _openRegister(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<AuthBloc>(),
          child: const RegisterPage(),
        ),
      ),
    );
  }
}

// ── Logged-in profile ────────────────────────────────────────────────────────

class _LoggedInProfile extends StatelessWidget {
  final AuthState authState;
  const _LoggedInProfile({required this.authState});

  @override
  Widget build(BuildContext context) {
    final user = authState.userInfo!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: false,
            backgroundColor: AppColors.background,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white70, size: 22),
                onPressed: () => _confirmLogout(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _LoggedInHeaderBanner(user: user),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 24),
                _buildMenuSection(
                  'Tài khoản',
                  _accountMenuItems(context),
                ),
                _buildMenuSection(
                  'Cài đặt',
                  _settingsMenuItems(context),
                ),
                _buildMenuSection(
                  'Pháp lý',
                  _legalMenuItems(context),
                ),
                const SizedBox(height: 16),
                _buildLogoutButton(context),
                const SizedBox(height: 40),
                _buildVersionInfo(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: OutlinedButton.icon(
          onPressed: () => _confirmLogout(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.redAccent,
            side: const BorderSide(color: Colors.redAccent, width: 0.8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.logout, size: 18),
          label: const Text(
            'Đăng xuất',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Bạn có chắc muốn đăng xuất?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Huỷ',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(const LogoutEvent());
            },
            child: const Text(
              'Đăng xuất',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Profile header banners ───────────────────────────────────────────────────

class _GuestHeaderBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1C1200), Color(0xFF0A0A0A)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            // App title row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.black,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'ShortMax',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Avatar placeholder with ring
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2.5),
                color: AppColors.surfaceVariant,
              ),
              child: const Icon(
                Icons.person_outline,
                color: AppColors.textSecondary,
                size: 44,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Chưa đăng nhập',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Đăng nhập để xem phim và lưu danh sách',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoggedInHeaderBanner extends StatelessWidget {
  final dynamic user;
  const _LoggedInHeaderBanner({required this.user});

  @override
  Widget build(BuildContext context) {
    final hasAvatar = user.avatarUrl != null && user.avatarUrl!.isNotEmpty;
    final displayName =
        (user.fullName as String).isNotEmpty ? user.fullName : user.username;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1C1200), Color(0xFF0A0A0A)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 48), // space for actions row
            // Avatar
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.surfaceVariant,
                backgroundImage: hasAvatar ? NetworkImage(user.avatarUrl!) : null,
                child: !hasAvatar
                    ? const Icon(
                        Icons.person,
                        color: AppColors.textSecondary,
                        size: 42,
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              displayName as String,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '@${user.username}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            // Member badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.4),
                ),
              ),
              child: const Text(
                '✦  Thành viên',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared menu builders ─────────────────────────────────────────────────────

Widget _buildMenuSection(String title, List<Widget> items) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.surfaceVariant, width: 0.5),
          ),
          child: Column(children: items),
        ),
      ],
    ),
  );
}

List<Widget> _accountMenuItems(BuildContext context) => [
  _ProfileMenuItem(
    icon: Icons.history_outlined,
    label: 'Lịch sử xem',
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WatchHistoryPage()),
    ),
  ),
  _ProfileMenuItem(
    icon: Icons.star_border_outlined,
    label: 'Phim yêu thích',
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<WatchlistCubit>(),
          child: const FavoritesPage(),
        ),
      ),
    ),
    isLast: true,
  ),
];

List<Widget> _settingsMenuItems(BuildContext context) => [
  _ProfileMenuItem(
    icon: Icons.notifications_outlined,
    label: 'Thông báo',
    onTap: () {},
  ),
  _ProfileMenuItem(
    icon: Icons.language_outlined,
    label: 'Ngôn ngữ',
    trailing: const Text(
      'Tiếng Việt',
      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
    ),
    onTap: () {},
  ),
  _ProfileMenuItem(
    icon: Icons.help_outline,
    label: 'Trợ giúp & Hỗ trợ',
    onTap: () {},
    isLast: true,
  ),
];

List<Widget> _legalMenuItems(BuildContext context) => [
  _ProfileMenuItem(
    icon: Icons.shield_outlined,
    label: 'Chính sách bảo mật',
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
    ),
  ),
  _ProfileMenuItem(
    icon: Icons.gavel_outlined,
    label: 'Điều khoản sử dụng',
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TermsPage()),
    ),
    isLast: true,
  ),
];

// ── Profile menu item ────────────────────────────────────────────────────────

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool isLast;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: isLast
              ? const BorderRadius.vertical(bottom: Radius.circular(14))
              : BorderRadius.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  trailing!,
                  const SizedBox(width: 6),
                ],
                Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            height: 0,
            thickness: 0.5,
            indent: 50,
            color: AppColors.surfaceVariant,
          ),
      ],
    );
  }
}

// ── Version info ─────────────────────────────────────────────────────────────

Widget _buildVersionInfo() {
  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Icon(Icons.play_arrow, color: Colors.black, size: 13),
          ),
          const SizedBox(width: 6),
          const Text(
            'ShortMax',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      const Text(
        'Phiên bản 1.0.0',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
      ),
    ],
  );
}

// ── Watchlist card ────────────────────────────────────────────────────────────

class _WatchlistCard extends StatelessWidget {
  final LikedMovieEntry entry;
  const _WatchlistCard({required this.entry});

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
                  if (entry.isHot)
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
                  // Star badge
                  Positioned(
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

// ── Generic placeholder screen ───────────────────────────────────────────────

class _PlaceholderScreen extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;

  const _PlaceholderScreen({
    required this.icon,
    required this.label,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 64),
            const SizedBox(height: 16),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              sublabel,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
