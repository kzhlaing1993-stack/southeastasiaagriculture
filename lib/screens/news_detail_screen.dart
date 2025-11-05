import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/api_service.dart';
import 'package:flutter_html/flutter_html.dart';

class NewsDetailScreen extends StatelessWidget {
  final Article article;
  const NewsDetailScreen({Key? key, required this.article}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: Text(article.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // image
              Image.network(
                ApiService.resolveImageUrl(article.image),
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Image.network('https://picsum.photos/800/400', width: double.infinity, height: 220, fit: BoxFit.cover),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${article.category} • ${article.tag}', style: const TextStyle(color: Colors.blueGrey, fontSize: 13)),
                    const SizedBox(height: 8),
                    Text(article.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Text(article.date, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    const SizedBox(height: 18),
                    // Render HTML details (the API returns HTML content)
                    if (article.details.trim().isNotEmpty)
                      Html(
                        data: article.details,
                        // basic styling can be provided here if desired
                      )
                    else
                      const Text('', style: TextStyle(fontSize: 16, height: 1.45)),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
