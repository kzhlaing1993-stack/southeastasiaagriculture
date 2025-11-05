import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/buyer.dart';
import '../services/api_service.dart';

class BuyerDetailScreen extends StatelessWidget {
  final Buyer buyer;
  const BuyerDetailScreen({Key? key, required this.buyer}) : super(key: key);

  void _copyToClipboard(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label copied')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: Text(buyer.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    ApiService.resolveImageUrl(buyer.image),
                    width: 160,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      width: 160,
                      height: 120,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.business, size: 48, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(buyer.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('${buyer.category}${buyer.subcategory.isNotEmpty ? ' • ${buyer.subcategory}' : ''}', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 12),
              if (buyer.address.isNotEmpty) ...[
                const Text('Address', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(buyer.address),
                const SizedBox(height: 12),
              ],
              if (buyer.phone.isNotEmpty) ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.phone),
                title: Text(buyer.phone),
                trailing: IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () => _copyToClipboard(context, 'Phone', buyer.phone),
                ),
              ),
              if (buyer.email.isNotEmpty) ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.email_outlined),
                title: Text(buyer.email),
                trailing: IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () => _copyToClipboard(context, 'Email', buyer.email),
                ),
              ),
              if (buyer.website.isNotEmpty) ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.language),
                title: Text(buyer.website),
                trailing: IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () => _copyToClipboard(context, 'Website', buyer.website),
                ),
              ),
              const SizedBox(height: 12),
              //if (buyer.regDate.isNotEmpty) Text('Registered: ${buyer.regDate}', style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ),
      ),
    );
  }
}
