import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/api_service.dart';
import 'news_detail_screen.dart';
import '../services/auth_service.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({Key? key}) : super(key: key);

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  String _selectedCategory = 'All';
  List<Article> _articles = [];
  int _page = 1;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  Future<void> _loadPage(int page) async {
    try {
      if (page == 1) {
        setState(() {
          _loading = true;
          _error = null;
        });
      } else {
        setState(() {
          _loadingMore = true;
        });
      }

      final list = await ApiService.fetchArticles(page: page);

      setState(() {
        if (page == 1) {
          _articles = list;
        } else {
          _articles.addAll(list);
        }
        _page = page;
        _hasMore = list.isNotEmpty; // simple heuristic: if API returns empty, no more pages
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore) return;
    await _loadPage(_page + 1);
  }

  bool _matchesCategory(Article a) {
    if (_selectedCategory.toLowerCase() == 'all') return true;
    final cat = a.category;
    return cat.toLowerCase().trim() == _selectedCategory.toLowerCase().trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text('News', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 28)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              // category row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _NewsCategory(label: 'All', active: _selectedCategory == 'All', onTap: () => setState(() => _selectedCategory = 'All')),
                    _NewsCategory(label: 'Agriculture', active: _selectedCategory == 'Agriculture', onTap: () => setState(() => _selectedCategory = 'Agriculture')),
                    _NewsCategory(label: 'Live Stock', active: _selectedCategory == 'Livestock', onTap: () => setState(() => _selectedCategory = 'Livestock')),
                    _NewsCategory(label: 'Fishery', active: _selectedCategory == 'Fishery', onTap: () => setState(() => _selectedCategory = 'Fishery')),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? Center(child: Text('Error: $_error'))
                        : (() {
                            final filtered = _articles.where(_matchesCategory).toList();
                            if (filtered.isEmpty) return const Center(child: Text('No articles'));
                            return ListView.separated(
                              itemCount: filtered.length + (_hasMore ? 1 : 0),
                              separatorBuilder: (_, __) => const SizedBox(height: 18),
                              itemBuilder: (context, index) {
                                if (index >= filtered.length) {
                                  // load more button
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                                    child: Center(
                                      child: _loadingMore
                                          ? const SizedBox(
                                              width: 28,
                                              height: 28,
                                              child: CircularProgressIndicator(strokeWidth: 2.8),
                                            )
                                          : ConstrainedBox(
                                              constraints: const BoxConstraints(minWidth: 160),
                                              child: ElevatedButton.icon(
                                                onPressed: _loadMore,
                                                icon: const Icon(Icons.refresh, size: 18),
                                                label: const Padding(
                                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                                  child: Text('Load more news', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                                ),
                                                style: ElevatedButton.styleFrom(
                                                  foregroundColor: Colors.white,
                                                  backgroundColor: Colors.green.withOpacity(0.8), // 40% transparent background
                                                  elevation: 2,
                                                  shadowColor: Colors.greenAccent.withOpacity(0.4),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // smaller padding
                                                ),
                                              ),
                                            ),
                                    ),
                                  );
                                }
                                final a = filtered[index];
                                return InkWell(
                                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => NewsDetailScreen(article: a))),
                                  child: Card(
                                    color: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    clipBehavior: Clip.hardEdge,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Image.network(
                                          ApiService.resolveImageUrl(a.image),
                                          height: 180,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (c, e, s) => Image.network('https://picsum.photos/800/400', height: 180, width: double.infinity, fit: BoxFit.cover),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(12.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('${a.category} News', style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
                                              const SizedBox(height: 6),
                                              Text(a.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  const Icon(Icons.access_time, size: 14),
                                                  const SizedBox(width: 6),
                                                  Text(a.tag, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          })(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        currentIndex: 1,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.black54,
        onTap: (i) async {
          if (i == 0) {
            Navigator.of(context).pushReplacementNamed('/home');
            return;
          }
          if (i == 1) return; // already on news

          if (i == 2) {
            final loggedIn = await AuthService.isLoggedIn();
            if (loggedIn) Navigator.of(context).pushReplacementNamed('/buyers_guide');
            else Navigator.of(context).pushNamed('/login');
            return;
          }

          if (i == 3) {
            final loggedIn = await AuthService.isLoggedIn();
            if (loggedIn) Navigator.of(context).pushReplacementNamed('/profile');
            else Navigator.of(context).pushNamed('/login');
            return;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.article), label: 'News'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_outline), label: 'Buyers Guide'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class _NewsCategory extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;
  const _NewsCategory({Key? key, required this.label, this.active = false, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 18),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 16, color: active ? Colors.black : Colors.black54)),
            const SizedBox(height: 6),
            Container(height: 3, width: 24, color: active ? Colors.blue : Colors.transparent),
          ],
        ),
      ),
    );
  }
}
