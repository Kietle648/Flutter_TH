import 'dart:convert';
import 'package:flutter/services.dart';

class BookService {
  Future<List<dynamic>> fetchBooks() async {
    // "API local" – đọc file JSON giống như gọi API thật
    final jsonString = await rootBundle.loadString('assets/api/books.json');
    return jsonDecode(jsonString);
  }
}
