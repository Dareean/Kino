import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/auth_controller.dart';
import '../models/movie_model.dart';

class DetailView extends ConsumerStatefulWidget {
  final Movie movie;

  const DetailView({super.key, required this.movie});

  @override
  ConsumerState<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends ConsumerState<DetailView> {
  Future<bool> _ensureAuthenticated(BuildContext context) async {
    final authState = ref.read(authControllerProvider);

    if (authState.isLoggedIn) {
      return true;
    }

    final hasAccounts = authState.hasAccounts;
    final routeName = hasAccounts ? '/login' : '/register';
    final navigator = Navigator.of(context);
    final result = await navigator.pushNamed(routeName);
    return result == true;
  }

  Future<void> _handleTrailerPress(BuildContext context) async {
    final authenticated = await _ensureAuthenticated(context);
    if (!authenticated || !mounted) {
      return;
    }

    await _openTrailer();
  }

  Future<void> _openTrailer() async {
    final messenger = ScaffoldMessenger.of(context);
    final trailerUrl = widget.movie.urlTrailer.trim();
    if (trailerUrl.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Trailer tidak tersedia.')),
      );
      return;
    }

    final uri = Uri.tryParse(trailerUrl);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Link trailer tidak valid.')),
      );
      return;
    }

    final canOpen = await canLaunchUrl(uri);
    if (!mounted) {
      return;
    }
    if (!canOpen) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka trailer.')),
      );
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) {
      return;
    }
    if (!launched) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka trailer.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final categories = movie.kategori.isEmpty ? const ['Kategori tidak tersedia'] : movie.kategori;
    // Extract year from tanggalRilis if possible
    String year = movie.tanggalRilis;
    final yearRegex = RegExp(r'\b(19|20)\d{2}\b');
    final match = yearRegex.firstMatch(year);
    if (match != null) {
      year = match.group(0)!;
    }

    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF1E212B),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: screenHeight * 0.4,
                pinned: true,
                stretch: true,
                backgroundColor: const Color(0xFF15171E),
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: 'movie-poster-${movie.id}',
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: movie.gambarSampul,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Container(
                            color: const Color(0xFF1E212B),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                const Color(0xFF1E212B).withValues(alpha: 0.2),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -32),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E212B),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 100), // padding bottom for fab
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.judul,
                          style: GoogleFonts.inter(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildMetaChip(Icons.star_rounded, '${movie.skorRating * 10}%', const Color(0xFFF5C518)),
                              const SizedBox(width: 8),
                              _buildMetaChip(Icons.calendar_today_rounded, year, const Color(0xFFA0A5B1)),
                              const SizedBox(width: 8),
                              ...categories.map((cat) => Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: _buildMetaChip(null, cat, const Color(0xFFA0A5B1)),
                              )),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'Ringkasan',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          movie.ringkasan,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            height: 1.5,
                            color: const Color(0xFFA0A5B1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _handleTrailerPress(context),
                icon: const Icon(Icons.play_arrow_rounded, color: Color(0xFF15171E)),
                label: Text(
                  'Tonton Trailer',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF15171E),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5C518),
                  elevation: 4,
                  shadowColor: const Color(0xFFF5C518).withValues(alpha: 0.4),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaChip(IconData? icon, String label, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF374151), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFA0A5B1),
            ),
          ),
        ],
      ),
    );
  }
}