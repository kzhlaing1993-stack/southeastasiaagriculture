import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/buyer.dart';
import 'buyer_detail.dart';

class BuyersGuideScreen extends StatefulWidget {
  const BuyersGuideScreen({Key? key}) : super(key: key);

  @override
  State<BuyersGuideScreen> createState() => _BuyersGuideScreenState();
}

class _BuyersGuideScreenState extends State<BuyersGuideScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Buyer> _items = [];
  bool _loading = false;
  int _page = 1;
  bool _hasMore = true;
  // Filter state
  String? _filterCategory;
  String? _filterSubcategory;
  String? _filterCountry;
  List<String> _categories = [];
  List<String> _subcategories = [];
  List<String> _countries = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
    _fetchFilterOptions();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadItems({bool refresh = false}) async {
    if (_loading) return;
    if (refresh) {
      _page = 1;
      _hasMore = true;
    }
    setState(() => _loading = true);
    try {
      final list = await ApiService.getBuyersGuide(q: _searchCtrl.text, page: _page);
      setState(() {
        if (refresh) _items = list;
        else _items.addAll(list);
        _hasMore = list.length >= 10; // server page size assumption

        // Fallback: if server options were not available, derive filter lists from loaded items
        if (_categories.isEmpty || _subcategories.isEmpty || _countries.isEmpty) {
          final cats = <String>{}..addAll(_categories);
          final subs = <String>{}..addAll(_subcategories);
          final ctrs = <String>{}..addAll(_countries);
          for (final b in _items) {
            final c = b.category.trim();
            final s = b.subcategory.trim();
            final t = b.country.trim();
            if (c.isNotEmpty) cats.add(c);
            if (s.isNotEmpty) subs.add(s);
            if (t.isNotEmpty) ctrs.add(t);
          }
          _categories = cats.toList()..sort();
          _subcategories = subs.toList()..sort();
          _countries = ctrs.toList()..sort();
        }
      });
    } catch (e) {
      // simple error handling
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _fetchFilterOptions() async {
    try {
      final opts = await ApiService.getBuyersGuideOptions();
      setState(() {
        _categories = opts['categories'] ?? [];
        _subcategories = opts['subcategories'] ?? [];
        _countries = opts['countries'] ?? [];
      });
    } catch (e) {
      // silently ignore; fallback to client-side collected options
    }
  }

  void _ensureOptionsPopulatedFromItems() {
    if (_categories.isNotEmpty && _subcategories.isNotEmpty && _countries.isNotEmpty) return;
    final cats = <String>{}..addAll(_categories);
    final subs = <String>{}..addAll(_subcategories);
    final ctrs = <String>{}..addAll(_countries);
    for (final b in _items) {
      final c = b.category.trim();
      final s = b.subcategory.trim();
      final t = b.country.trim();
      if (c.isNotEmpty) cats.add(c);
      if (s.isNotEmpty) subs.add(s);
      if (t.isNotEmpty) ctrs.add(t);
    }
    setState(() {
      _categories = cats.toList()..sort();
      _subcategories = subs.toList()..sort();
      _countries = ctrs.toList()..sort();
    });
  }

  void _onSearchSubmitted(String q) {
    _page = 1;
    _hasMore = true;
    _items = [];
    _loadItems(refresh: true);
  }

  bool _matchesFilters(Buyer b) {
    String norm(String? s) => (s ?? '').toString().trim().toLowerCase();
    final catFilter = norm(_filterCategory);
    final subFilter = norm(_filterSubcategory);
    final ctrFilter = norm(_filterCountry);

    final cat = norm(b.category);
    final sub = norm(b.subcategory);
    final ctr = norm(b.country);

    if (catFilter.isNotEmpty && cat != catFilter) return false;
    if (subFilter.isNotEmpty && sub != subFilter) return false;
    if (ctrFilter.isNotEmpty && ctr != ctrFilter) return false;
    return true;
  }

  Future<void> _openFilterDialog() async {
    // If no options loaded yet, try to fetch them from server first so dropdowns
    // reflect the full DB. If the server isn't reachable, we'll fall back to
    // deriving options from already-loaded items.
    if (_categories.isEmpty && _subcategories.isEmpty && _countries.isEmpty) {
      await _fetchFilterOptions();
    }

    // Ensure fallback population from loaded items if server options were empty
    _ensureOptionsPopulatedFromItems();

    // use empty-string locals to simplify dropdown values
    String selCat = _filterCategory ?? '';
    String selSub = _filterSubcategory ?? '';
    String selCtr = _filterCountry ?? '';

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text('Filters', style: TextStyle(fontWeight: FontWeight.w700)),
          content: StatefulBuilder(builder: (ctx, setSt) {
            if (_loading && _categories.isEmpty && _countries.isEmpty) {
              // still loading first page
              return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
            }

            if (_categories.isEmpty && _subcategories.isEmpty && _countries.isEmpty) {
              return const SizedBox(height: 80, child: Center(child: Text('No filter options available')));
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // category
                DropdownButtonFormField<String>(
                  value: selCat,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [const DropdownMenuItem(value: '', child: Text('All'))] + _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setSt(() {
                    selCat = v ?? '';
                    // when category changes, clear subcategory selection
                    selSub = '';
                  }),
                ),
                const SizedBox(height: 12),
                // subcategory
                DropdownButtonFormField<String>(
                  value: selSub,
                  decoration: const InputDecoration(labelText: 'Subcategory'),
                  items: [const DropdownMenuItem(value: '', child: Text('All'))] + _subcategories.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setSt(() => selSub = v ?? ''),
                ),
                const SizedBox(height: 12),
                // country
                DropdownButtonFormField<String>(
                  value: selCtr,
                  decoration: const InputDecoration(labelText: 'Country'),
                  items: [const DropdownMenuItem(value: '', child: Text('All'))] + _countries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setSt(() => selCtr = v ?? ''),
                ),
              ],
            );
          }),
          actions: [
            TextButton(onPressed: () {
              // clear filters
              selCat = '';
              selSub = '';
              selCtr = '';
              setState(() { _filterCategory = null; _filterSubcategory = null; _filterCountry = null; });
              Navigator.of(ctx).pop();
            }, child: const Text('Clear')),
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(onPressed: () {
              setState(() {
                _filterCategory = selCat.isEmpty ? null : selCat;
                _filterSubcategory = selSub.isEmpty ? null : selSub;
                _filterCountry = selCtr.isEmpty ? null : selCtr;
              });
              Navigator.of(ctx).pop();
            }, child: const Text('Apply')),
          ],
        );
      },
    );
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        border: InputBorder.none,
                      ),
                      onSubmitted: _onSearchSubmitted,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.tune, color: Colors.grey.shade600),
                    onPressed: _openFilterDialog,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(Buyer b) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => BuyerDetailScreen(buyer: b)));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                ApiService.resolveImageUrl(b.image),
                width: 96,
                height: 96,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, st) => Container(
                  width: 96,
                  height: 96,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.business, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A3F5A))),
                  const SizedBox(height: 6),
                  Text(b.category + (b.subcategory.isNotEmpty ? ' - ${b.subcategory}' : ''), style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 6),
                  Text(b.country, style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text('Buyers Guide', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 28)),
      ),
      body: Column(
        children: [
          _buildSearchBox(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _loadItems(refresh: true),
              child: ListView.builder(
                itemCount: ( () {
                  final filtered = _items.where(_matchesFilters).toList();
                  return filtered.length + (_hasMore ? 1 : 0);
                }()) ,
                itemBuilder: (ctx, i) {
                  final filtered = _items.where(_matchesFilters).toList();
                  if (i < filtered.length) return _buildItem(filtered[i]);
                  // Load more tile
                  if (_loading) return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Center(
                      child: _loading
                          ? const SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(strokeWidth: 2.8),
                            )
                          : ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 160),
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  _page++;
                                  _loadItems();
                                },
                                icon: const Icon(Icons.refresh, size: 18),
                                label: const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                  child: Text('Load more', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                ),
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.green.withOpacity(0.8),
                                  elevation: 2,
                                  shadowColor: Colors.greenAccent.withOpacity(0.4),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        currentIndex: 2,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.black54,
        onTap: (i) async {
          if (i == 0) {
            Navigator.of(context).pushReplacementNamed('/home');
            return;
          }
          if (i == 1) {
            Navigator.of(context).pushReplacementNamed('/news');
            return;
          }
          if (i == 2) {
            // already on Buyers Guide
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
