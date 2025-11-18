import 'package:flutter/material.dart';
import '../../services/book_service.dart';
import '../reader_screen.dart';

class BookListScreen extends StatelessWidget {
  const BookListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách sách')),
      body: FutureBuilder(
        future: BookService().fetchBooks(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());

          final books = snap.data as List;

          return ListView.builder(
            itemCount: books.length,
            itemBuilder: (_, i) {
              final b = books[i];
              return ListTile(
                title: Text(b['title']),
                subtitle: Text(b['author']),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReaderScreen(
                        bookId: b['id'],
                        title: b['title'],
                        file: b['file'],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
