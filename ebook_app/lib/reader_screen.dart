import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/reading_provider.dart';
import '../db_helper.dart';

class ReaderScreen extends StatefulWidget {
  final String bookId;
  final String title;
  final String file;

  const ReaderScreen({
    super.key,
    required this.bookId,
    required this.title,
    required this.file,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  List<String> pages = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadBook();
  }

  Future<void> loadBook() async {
    // Load file txt
    final text = await rootBundle.loadString(widget.file);
    pages = text.split("\n\n"); // chia trang theo 2 dòng trống

    // load cài đặt từ DB
    final setting = await DBHelper().getSettings(widget.bookId);
    final provider = Provider.of<ReadingProvider>(context, listen: false);

    if (setting != null) {
      provider.currentPage = setting['lastPage'];
      provider.fontSize = setting['fontSize'];
      provider.isDarkMode = setting['isDark'] == 1;
    }

    setState(() => loading = false);
  }

  Future<void> saveSetting() async {
    final provider = Provider.of<ReadingProvider>(context, listen: false);
    await DBHelper().saveSettings(
      bookId: widget.bookId,
      lastPage: provider.currentPage,
      fontSize: provider.fontSize,
      isDark: provider.isDarkMode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ReadingProvider>(context);

    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: provider.isDarkMode ? Colors.black : Colors.white,
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () {
              provider.toggleDarkMode();
              saveSetting();
            },
          ),
        ],
      ),
      body: PageView.builder(
        controller: PageController(initialPage: provider.currentPage),
        onPageChanged: (p) {
          provider.setPage(p);
          saveSetting();
        },
        itemCount: pages.length,
        itemBuilder: (_, index) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(16),
            child: Text(
              pages[index],
              style: TextStyle(
                fontSize: provider.fontSize,
                color: provider.isDarkMode ? Colors.white : Colors.black,
              ),
            ),
          );
        },
      ),

      // thanh điều khiển cỡ chữ
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: () {
                provider.decreaseFont();
                saveSetting();
              },
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                provider.increaseFont();
                saveSetting();
              },
            ),
          ],
        ),
      ),
    );
  }
}
