import 'package:flutter/material.dart';
// no async timers here; search navigates to a dedicated results page
import '../models/article.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'news_detail_screen.dart';
import 'search_news.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _LatestMarketCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _LatestMarketCard({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final title = data['title']?.toString() ?? '';
    final location = data['location']?.toString() ?? '';
    final date = data['created_at']?.toString() ?? '';
    final rows = (data['rows'] is List) ? List<Map<String, dynamic>>.from((data['rows'] as List).map((e) => (e is Map) ? Map<String, dynamic>.from(e) : <String,dynamic>{})) : <Map<String,dynamic>>[];
    // design: wide rounded card with subtle shadow, avatar left, title & meta, two-column price table
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))],
      ),
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Center(
                        // prefer a bundled chicken image, fall back to the pets icon if asset missing
                        child: Image.asset(
                          'assets/hen.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.contain,
                          errorBuilder: (c, e, s) => const Icon(Icons.pets, size: 28, color: Colors.black87),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text('${location.toUpperCase()}  -  $date', style: const TextStyle(fontSize: 11, color: Colors.black54, letterSpacing: 0.6)),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // table: 3 columns x 6 rows, row 0 is header, column 0 is row header
                Table(
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(3),
                    2: FlexColumnWidth(3),
                  },
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: List.generate(6, (rowIndex) {
                    if (rowIndex == 0) {
                      // header row
                      return TableRow(children: [
                        Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Container()),
                        Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Text('ခြံဖမ်းစျေး', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54))),
                        Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Text('ဒိုင်ရောင်းစျေး', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54))),
                      ]);
                    }

                    final dataIndex = rowIndex - 1;
                    final Map<String, dynamic>? r = (dataIndex < rows.length) ? rows[dataIndex] : null;
                    final rowHeader = r != null ? (r['label']?.toString() ?? '') : '';
                    final leftVal = r != null ? (r['left']?.toString() ?? '') : '';
                    final rightVal = r != null ? (r['right']?.toString() ?? '') : '';

                    return TableRow(children: [
                      // first column is the row header (left-aligned)
                      Padding(padding: const EdgeInsets.symmetric(vertical: 10.0), child: Text(rowHeader, style: const TextStyle(fontSize: 12, color: Colors.black54))),
                      // center column
                      Padding(padding: const EdgeInsets.symmetric(vertical: 6.0), child: Text(leftVal, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600))),
                      // right column
                      Padding(padding: const EdgeInsets.symmetric(vertical: 6.0), child: Text(rightVal, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600))),
                    ]);
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';
  List<Article> _articles = [];
  // keep a copy of the full list so local search can always operate on
  // the original dataset instead of progressively filtering the already
  // filtered list.
  List<Article> _allArticles = [];
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _latestMarket;
  final TextEditingController _searchCtrl = TextEditingController();
  

  @override
  void initState() {
    super.initState();
    ApiService.fetchArticles().then((list) {
      setState(() {
        _articles = list;
        _allArticles = List<Article>.from(list);
        _loading = false;
        _error = null;
      });
    }).catchError((e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    });
    // fetch latest market row for the home card
    ApiService.fetchLatestMarket().then((m) {
      setState(() => _latestMarket = m);
    }).catchError((_) {
      // ignore - keep null
    });
    // note: search now navigates to a dedicated results page on submit
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesCategory(Article a) {
    if (_selectedCategory.toLowerCase() == 'all') return true;
    final cat = a.category;
    return cat.toLowerCase().trim() == _selectedCategory.toLowerCase().trim();
  }

  @override
  Widget build(BuildContext context) {
  final filtered = _articles.where(_matchesCategory).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset('assets/full_logo.jpg', width: 110, height: 40, fit: BoxFit.contain),
                  // tappable notification icon -> open NotificationScreen
                  InkWell(
                    onTap: () => Navigator.of(context).pushNamed('/notifications'),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(Icons.notifications_none, size: 22),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Search bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.black26),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Search',
                          border: InputBorder.none,
                        ),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (val) {
                          final q = val.trim();
                          if (q.isEmpty) return;
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => SearchNewsScreen(query: q)),
                          );
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.clear, color: Colors.black26),
                      onPressed: () {
                        _searchCtrl.clear();
                        // restore original list when clearing search
                        setState(() {
                          _articles = List<Article>.from(_allArticles);
                          _loading = false;
                          _error = null;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Trending header
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     const Text('Trending', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              //     TextButton(onPressed: () => Navigator.of(context).pushNamed('/news'), child: const Text('See all')),
              //   ],
              // ),

              // const SizedBox(height: 12),

              // // Trending carousel placed here (under Trending header)
              // if (_loading) const SizedBox(height: 220, child: Center(child: CircularProgressIndicator())),
              // if (!_loading && _error != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Center(child: Text('Error: $_error'))),
              // if (!_loading && _error == null && _articles.isNotEmpty) _TrendingCarousel(articles: _articles),

              const SizedBox(height: 12),
              // Latest market card (inserted between Trending and Latest)
              if (_latestMarket != null) _LatestMarketCard(data: _latestMarket!),
              const SizedBox(height: 18),

              // Latest header (moved outside Trending)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Latest News', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  TextButton(onPressed: () => Navigator.of(context).pushNamed('/news'), child: const Text('See all')),
                ],
              ),

              // simple category tabs row (interactive)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _CategoryChip(label: 'All', active: _selectedCategory == 'All', onTap: () => setState(() => _selectedCategory = 'All')),
                    _CategoryChip(label: 'Agriculture', active: _selectedCategory == 'Agriculture', onTap: () => setState(() => _selectedCategory = 'Agriculture')),
                    _CategoryChip(label: 'Live Stock', active: _selectedCategory == 'Livestock', onTap: () => setState(() => _selectedCategory = 'Livestock')),
                    _CategoryChip(label: 'Fishery', active: _selectedCategory == 'Fishery', onTap: () => setState(() => _selectedCategory = 'Fishery')),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Make the article list the only scrollable area
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? Center(child: Text('Error: $_error'))
                              : filtered.isEmpty
                            ? const Center(child: Text('No articles'))
                            : ListView.separated(
                                // show up to 6 items on the home list; ensure int type
                                itemCount: filtered.length > 6 ? 6 : filtered.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final a = filtered[index];
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => NewsDetailScreen(article: a),
                                      ),
                                    ),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        ApiService.resolveImageUrl(a.image),
                                        width: 80,
                                        height: 60,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => Image.network('https://picsum.photos/120/80', width: 80, height: 60, fit: BoxFit.cover),
                                      ),
                                    ),
                                    title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 6),
                                        Text(a.tag, style: const TextStyle(fontSize: 12)),
                                      ],
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        currentIndex: 0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.black54,
        onTap: (i) async {
          if (i == 1) {
            Navigator.of(context).pushReplacementNamed('/news');
            return;
          }

          // Buyers Guide (index 2) - only allow access when logged in
          if (i == 2) {
            final loggedIn = await AuthService.isLoggedIn();
            if (loggedIn) {
              Navigator.of(context).pushReplacementNamed('/buyers_guide');
            } else {
              Navigator.of(context).pushNamed('/login');
            }
            return;
          }

          if (i == 3) {
            final loggedIn = await AuthService.isLoggedIn();
            if (loggedIn) {
              Navigator.of(context).pushReplacementNamed('/profile');
            } else {
              Navigator.of(context).pushNamed('/login');
            }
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

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;
  const _CategoryChip({Key? key, required this.label, this.active = false, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: active ? Colors.blue : Colors.transparent, width: 2)),
        ),
        child: Text(label, style: TextStyle(color: active ? Colors.blue : Colors.black54)),
      ),
    );
  }
}

class _TrendingCarousel extends StatefulWidget {
  final List<Article> articles;
  const _TrendingCarousel({Key? key, required this.articles}) : super(key: key);

  @override
  State<_TrendingCarousel> createState() => _TrendingCarouselState();
}

class _TrendingCarouselState extends State<_TrendingCarousel> {
  late final PageController _pc;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _pc = PageController(viewportFraction: 0.95);
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.articles.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: _pc,
            itemCount: items.length,
            onPageChanged: (p) => setState(() => _current = p),
            itemBuilder: (context, index) {
              final a = items[index];
              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  clipBehavior: Clip.hardEdge,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(
                        ApiService.resolveImageUrl(a.image),
                        height: 140,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Image.network('https://picsum.photos/800/400', height: 140, width: double.infinity, fit: BoxFit.cover),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${a.category} News', style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
                            const SizedBox(height: 6),
                            Text(a.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Row(children: [const Icon(Icons.location_on_outlined, size: 14), const SizedBox(width: 4), Text(a.tag, style: const TextStyle(fontSize: 12, color: Colors.black54))]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(items.length, (i) {
            final active = i == _current;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 18 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: active ? Colors.green : Colors.black26,
                borderRadius: BorderRadius.circular(8),
              ),
            );
          }),
        ),
      ],
    );
  }
}
