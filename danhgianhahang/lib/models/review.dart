class Review {
  final int id;
  final int restaurantId;
  final int userId;
  final int rating;
  final String comment;
  final String? imagePath;
  final String createdAt;

  Review({
    required this.id,
    required this.restaurantId,
    required this.userId,
    required this.rating,
    required this.comment,
    this.imagePath,
    required this.createdAt,
  });
}
