import 'dart:convert';
import 'package:flutter/services.dart';

class RestaurantService {
  Future<List<dynamic>> loadRestaurantsFromAssets() async {
    final data = await rootBundle.loadString('assets/api/restaurants.json');
    return jsonDecode(data);
  }
}
