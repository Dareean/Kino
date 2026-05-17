import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/auth_controller.dart';
import '../controllers/movie_catalog_controller.dart';
import 'detail_view.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final PageController _heroController = PageController(viewportFraction: 0.88);
  bool _isSearchVisible = false;
  int _activeHeroIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _heroController.dispose();
    super.dispose();
  }

  Future<void> _openUserMenu() async {
    final authState = ref.read(authControllerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (authState.isLoggedIn) {
      final action = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: const Color(0xFF1E212B),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) {
          final user = authState.currentUser;
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.name ?? 'User',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '-',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFA0A5B1),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.logout_rounded, color: Color(0xFFF5C518)),
                    title: Text(
                      'Logout',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => navigator.pop('logout'),
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (!mounted) return;
      if (action == 'logout') {
        await ref.read(authControllerProvider.notifier).logout();
        messenger.showSnackBar(
          const SnackBar(content: Text('Berhasil logout.')),
        );
      }
      return;
    }

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1E212B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Akun Kino',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Silakan login atau daftar untuk lanjut menonton trailer.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 1.4,
                    color: const Color(0xFFA0A5B1),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.login_rounded, color: Color(0xFFF5C518)),
                  title: Text(
                    'Login',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => navigator.pop('login'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFFF5C518)),
                  title: Text(
                    'Daftar',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => navigator.pop('register'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    final routeName = action == 'login' ? '/login' : '/register';
    final result = await navigator.pushNamed(routeName);
    if (!mounted) return;

    if (result == true) {
      final user = ref.read(authControllerProvider).currentUser;
      messenger.showSnackBar(
        SnackBar(content: Text('Selamat datang, ${user?.name ?? 'User'}!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final state = ref.watch(movieCatalogControllerProvider);
    final visibleMovies = state.visibleMovies;

    if (state.showsInitialLoading) {
      return const _LoadingHome();
    }

    if (state.showsInitialError) {
      return _ErrorHome(
        message: state.errorMessage ?? 'Gagal memuat data film.',
        onRetry: () => ref.read(movieCatalogControllerProvider.notifier).loadMovies(refresh: true),
      );
    }

    final heroMovies = visibleMovies.take(5).toList();
    final showHeroSection = heroMovies.isNotEmpty && !_isSearchVisible && state.query.isEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF15171E),
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 12),
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: AppBar(
              backgroundColor: const Color(0xFF15171E).withValues(alpha: 0.42),
              elevation: 0,
              centerTitle: false,
              title: Text(
                'KINO',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFF5C518),
                  letterSpacing: 1.2,
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    _isSearchVisible ? Icons.search_off_rounded : Icons.search_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      _isSearchVisible = !_isSearchVisible;
                      if (!_isSearchVisible) {
                        _searchController.clear();
                        ref.read(movieCatalogControllerProvider.notifier).setQuery('');
                      }
                    });
                  },
                ),
                IconButton(
                  icon: Icon(
                    authState.isLoggedIn ? Icons.person_rounded : Icons.person_outline_rounded,
                    color: Colors.white,
                  ),
                  onPressed: _openUserMenu,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(movieCatalogControllerProvider.notifier).loadMovies(refresh: true),
        color: const Color(0xFFF5C518),
        backgroundColor: const Color(0xFF1E212B),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight),
            ),
            if (_isSearchVisible)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => ref.read(movieCatalogControllerProvider.notifier).setQuery(value),
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Cari judul, ringkasan, atau kategori',
                      hintStyle: const TextStyle(color: Color(0xFFA0A5B1)),
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFA0A5B1)),
                      filled: true,
                      fillColor: const Color(0xFF1E212B),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            
            if (showHeroSection) ...[
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 280,
                  child: PageView.builder(
                    controller: _heroController,
                    onPageChanged: (index) {
                      setState(() {
                        _activeHeroIndex = index;
                      });
                    },
                    itemCount: heroMovies.length,
                    itemBuilder: (context, index) {
                      final movie = heroMovies[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DetailView(movie: movie),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: CachedNetworkImage(
                                  imageUrl: movie.gambarSampul,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(color: const Color(0xFF1E212B)),
                                  errorWidget: (context, url, error) => Container(color: const Color(0xFF1E212B)),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      const Color(0xFF15171E).withValues(alpha: 0.55),
                                      const Color(0xFF15171E).withValues(alpha: 0.95),
                                    ],
                                    stops: const [0.25, 0.75, 1.0],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 24,
                                right: 24,
                                bottom: 20,
                                child: Text(
                                  movie.judul,
                                  style: GoogleFonts.inter(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      heroMovies.length,
                      (index) => Container(
                        width: _activeHeroIndex == index ? 18 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: _activeHeroIndex == index
                              ? const Color(0xFFF5C518)
                              : Colors.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Text(
                  'Sedang Tayang',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            
            SliverToBoxAdapter(
              child: SizedBox(
                height: 36,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  itemCount: state.availableCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = state.availableCategories[index];
                    final isSelected = category == state.selectedCategory;

                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) => ref.read(movieCatalogControllerProvider.notifier).setCategory(category),
                      labelStyle: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? const Color(0xFF15171E) : const Color(0xFFFFFFFF),
                      ),
                      selectedColor: const Color(0xFFF5C518),
                      backgroundColor: const Color(0xFF1E212B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFFF5C518) : const Color(0xFF374151),
                        ),
                      ),
                      showCheckmark: false,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            if (state.isRefreshing)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(minHeight: 2, color: Color(0xFFF5C518), backgroundColor: Color(0xFF1E212B)),
                ),
              ),
            if (visibleMovies.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(
                  query: state.query,
                  selectedCategory: state.selectedCategory,
                  onClear: () {
                    _searchController.clear();
                    ref.read(movieCatalogControllerProvider.notifier).clearFilters();
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 24,
                    childAspectRatio: 0.58,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final movie = visibleMovies[index];
                      final displayCategory = movie.kategori.isNotEmpty ? movie.kategori.first : 'Umum';

                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DetailView(movie: movie),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Hero(
                                tag: 'movie-poster-${movie.id}',
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: movie.gambarPoster,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    placeholder: (context, url) => Container(
                                      color: const Color(0xFF1E212B),
                                    ),
                                    errorWidget: (context, url, error) => Container(
                                      color: const Color(0xFF1E212B),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        color: Color(0xFFA0A5B1),
                                        size: 34,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              movie.judul,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$displayCategory • ${movie.skorRating * 10}%',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFA0A5B1),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: visibleMovies.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String query;
  final String selectedCategory;
  final VoidCallback onClear;

  const _EmptyState({
    required this.query,
    required this.selectedCategory,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasFilters = query.isNotEmpty || selectedCategory != 'Semua';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF1E212B),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 34,
                color: Color(0xFFA0A5B1),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasFilters ? 'Tidak ada film yang cocok' : 'Belum ada data film',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Coba ubah kata kunci atau filter kategori.'
                  : 'Tarik ke bawah untuk memuat ulang data film.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.6,
                color: const Color(0xFFA0A5B1),
              ),
            ),
            if (hasFilters) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: onClear,
                style: TextButton.styleFrom(foregroundColor: const Color(0xFFF5C518)),
                child: const Text('Hapus filter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoadingHome extends StatelessWidget {
  const _LoadingHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF15171E),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(strokeWidth: 2.6, color: Color(0xFFF5C518)),
            ),
            const SizedBox(height: 16),
            Text(
              'Memuat film...',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFA0A5B1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorHome extends StatelessWidget {
  final Future<void> Function() onRetry;
  final String message;

  const _ErrorHome({required this.onRetry, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF15171E),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E212B),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  size: 34,
                  color: Color(0xFFA0A5B1),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Oops, ada kendala',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  height: 1.6,
                  color: const Color(0xFFA0A5B1),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => onRetry(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5C518),
                  foregroundColor: const Color(0xFF15171E),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Coba lagi',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}