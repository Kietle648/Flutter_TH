class Restaurant {
  final int? id;
  final String name;
  final String address;
  final String image;
  final double avgRating;

  Restaurant({
    this.id,
    required this.name,
    required this.address,
    required this.image,
    this.avgRating = 0,
  });

  factory Restaurant.fromMap(Map<String, dynamic> m) => Restaurant(
        id: m['id'],
        name: m['name'],
        address: m['address'],
        image: m['image'],
        avgRating: m['avgRating'] ?? 0,
      );
}
