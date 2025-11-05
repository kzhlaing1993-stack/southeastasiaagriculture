class Buyer {
  final int id;
  final String name;
  final String phone;
  final String email;
  final String website;
  final String address;
  final String category;
  final String subcategory;
  final String country;
  final String image;
  final String regDate;

  Buyer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.website,
    required this.address,
    required this.category,
    required this.subcategory,
    required this.country,
    required this.image,
    required this.regDate,
  });

  factory Buyer.fromJson(Map<String, dynamic> json) {
    int parseId(dynamic v) {
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    String _s(dynamic v) => v == null ? '' : v.toString();

    return Buyer(
      id: parseId(json['id'] ?? json['ID'] ?? json['Id'] ?? 0),
      name: _s(json['name'] ?? json['company'] ?? json['title'] ?? ''),
      phone: _s(json['phone'] ?? ''),
      email: _s(json['email'] ?? ''),
      website: _s(json['website'] ?? ''),
      address: _s(json['address'] ?? ''),
      category: _s(json['category'] ?? ''),
      subcategory: _s(json['subcategory'] ?? json['sub_category'] ?? ''),
      country: _s(json['country'] ?? ''),
      image: _s(json['image'] ?? json['image_url'] ?? ''),
      regDate: _s(json['reg_date'] ?? json['created_at'] ?? ''),
    );
  }
}
