import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/api_service.dart';
import 'news_detail_screen.dart';

class SearchNewsScreen extends StatefulWidget {
  final String query;
  const SearchNewsScreen({Key? key, required this.query}) : super(key: key);

  @override
  State<SearchNewsScreen> createState() => _SearchNewsScreenState();
}

class _SearchNewsScreenState extends State<SearchNewsScreen> {
  final List<Article> _results = [];
  bool _loading = true;
  String? _error;
  int _page = 1;
  bool _hasMore = false;
  static const int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  Future<void> _loadPage() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ApiService.searchArticles(widget.query, page: _page);
      if (!mounted) return;
      setState(() {
        _results.addAll(list);
        _hasMore = list.length >= _pageSize;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loading) return;
    _page += 1;
    await _loadPage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Search: "${widget.query}"'),
        backgroundColor: Colors.green,
      ),
      body: _loading && _results.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _results.isEmpty
                  ? const Center(child: Text('No results'))
                  : Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            itemCount: _results.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final a = _results[index];
                              return ListTile(
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => NewsDetailScreen(article: a))),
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
                        if (_hasMore)
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 14)),
                                onPressed: _loadMore,
                                child: const Text('Load more', style: TextStyle(fontSize: 16)),
                              ),
                            ),
                          ),
                      ],
                    ),
    );
  }
}
