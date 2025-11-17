import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/anime_provider.dart';
import '../providers/favorite_provider.dart';
import '../widgets/anime_card.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/bottom_navbar.dart';
import 'favorites_page.dart';
import 'profile_page.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  AnimeProvider? _animeProv;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _animeProv = Provider.of<AnimeProvider>(context, listen: false);
      _animeProv!.loadTopAnime();
    });
  }

  Future<void> _refresh() async => await _animeProv!.loadTopAnime();

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);

    switch (index) {
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FavoritesPage()),
        ).then((_) {
          if (mounted) setState(() => _currentIndex = 0);
        });
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfilePage()),
        ).then((_) {
          if (mounted) setState(() => _currentIndex = 0);
        });
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final animeProv = Provider.of<AnimeProvider>(context);
    final favProv = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0D),
      bottomNavigationBar: BottomNavbar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
      body: Stack(
        children: [
          // ===== BACKGROUND GRADIENT =====
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF15151C),
                    Color(0xFF0A0A0D),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // ===== TOP ORNAMENT =====
          Positioned(
            top: -60,
            left: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.deepPurpleAccent.withOpacity(0.25),
                shape: BoxShape.circle,
              ),
            ),
          ),

          RefreshIndicator(
            onRefresh: _refresh,
            color: Colors.deepPurpleAccent,
            backgroundColor: Colors.black,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                const SizedBox(height: 30),

                // ===== HEADER =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Top Anime",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Discover the most popular anime right now",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.85,
                  child: Builder(
                    builder: (_) {
                      if (animeProv.loading) {
                        return GridView.builder(
                          padding: const EdgeInsets.all(14),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.62,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          itemCount: 6,
                          itemBuilder: (_, __) =>
                              const ShimmerLoading(height: 260),
                        );
                      }

                      if (animeProv.error != null) {
                        return Center(
                          child: Text(
                            "Error: ${animeProv.error}",
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        );
                      }

                      final list = animeProv.animes;

                      return GridView.builder(
                        padding: const EdgeInsets.all(14),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.62,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemCount: list.length,
                        itemBuilder: (ctx, idx) {
                          final a = list[idx];
                          return AnimeCard(
                            anime: a,
                            isFav: favProv.isFavorite(a.malId),
                            onFavToggle: () => favProv.toggleFavorite(a.malId),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailPage(anime: a),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
