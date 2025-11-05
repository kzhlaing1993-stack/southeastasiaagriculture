import 'package:flutter/material.dart';
import '../services/api_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _loading = false;
  int _page = 1;
  final int _perPage = 20;
  List<Map<String, dynamic>> _items = [];
  int _total = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _page = 1;
      });
    } else {
      setState(() => _loading = true);
    }

    try {
      final res = await ApiService.fetchNotifications(page: _page, perPage: _perPage);
      final List<dynamic> list = res['notifications'] as List<dynamic>? ?? [];
      final items = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();

      setState(() {
        if (refresh) {
          _items = items;
        } else {
          if (_page == 1) _items = items; else _items.addAll(items);
        }
        _total = res['total'] ?? _items.length;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // mark-as-read behavior not supported by current schema (no-op)

  Widget _notifCard(Map<String, dynamic> item) {
  final title = item['title']?.toString() ?? '';
  // DB column name is `text` in the provided schema
  final body = item['text']?.toString() ?? '';
  final created = item['created_at']?.toString() ?? '';

    Widget leading;
    if (item.containsKey('data') && item['data'] is Map && item['data']['image'] != null) {
      final img = item['data']['image'].toString();
      leading = CircleAvatar(backgroundImage: NetworkImage(img));
    } else {
      leading = const CircleAvatar(backgroundColor: Colors.red, child: Icon(Icons.notifications, color: Colors.white));
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(body, style: const TextStyle(color: Colors.black87)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(created, style: const TextStyle(color: Colors.black45, fontSize: 12)),
              const SizedBox(height: 8),
              const SizedBox(height: 0),
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Notification', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700)),
        // actions: [
        //   IconButton(
        //     onPressed: _markAllRead,
        //     icon: const Icon(Icons.done_all, color: Colors.black54),
        //     tooltip: 'Mark all read',
        //   )
        // ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: RefreshIndicator(
            onRefresh: () => _loadNotifications(refresh: true),
            child: Builder(builder: (ctx) {
              if (_loading && _items.isEmpty) {
                return const Center(child: Padding(padding: EdgeInsets.only(top: 24.0), child: CircularProgressIndicator()));
              }

              if (_items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 32.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error == null ? 'No notifications' : 'Failed to load notifications', style: const TextStyle(fontSize: 16, color: Colors.black54)),
                        const SizedBox(height: 12),
                        if (_error != null) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Text(_error!, style: const TextStyle(fontSize: 12, color: Colors.red), textAlign: TextAlign.center),
                          ),
                          const SizedBox(height: 12),
                        ],
                        ElevatedButton.icon(onPressed: () => _loadNotifications(refresh: true), icon: const Icon(Icons.refresh), label: const Text('Retry')),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: _items.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (ctx, idx) {
                  if (idx == _items.length) {
                    // Load more tile
                    if (_items.length < _total) {
                      return Center(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            setState(() => _page += 1);
                            _loadNotifications();
                          },
                          icon: const Icon(Icons.more_horiz),
                          label: const Text('Load more'),
                          style: ElevatedButton.styleFrom(shape: const StadiumBorder()),
                        ),
                      );
                    }
                    return const SizedBox(height: 24);
                  }

                  final item = _items[idx];
                  return _notifCard(item);
                },
              );
            }),
          ),
        ),
      ),
    );
  }
}
