// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../db_helper.dart';
import '../widgets/expense_pie_chart.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  final String email;

  const HomeScreen({super.key, required this.userId, required this.email});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final data = await DBHelper().getTransactionsByUser(widget.userId);
    setState(() {
      _transactions = data;
    });
  }

  Map<String, double> _groupByCategory() {
    final Map<String, double> result = {};
    for (var t in _transactions) {
      final category = t['category'] as String;
      final amount = (t['amount'] as num).toDouble();
      result[category] = (result[category] ?? 0) + amount;
    }
    return result;
  }

  double _totalAmount() {
    return _transactions.fold<double>(
        0, (p, e) => p + (e['amount'] as num).toDouble());
  }

  Future<void> _goToAddTransaction() async {
    final added = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(userId: widget.userId),
      ),
    );

    if (added == true) {
      _loadTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final chartData = _groupByCategory();
    final total = _totalAmount();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            pinned: true,
            expandedHeight: 120,
            title: const Text('Quản lý chi tiêu cá nhân'),
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 16),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    'Xin chào, ${widget.email}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Tổng chi tiêu: ${total.toStringAsFixed(0)} VNĐ',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: ExpensePieChart(dataByCategory: chartData),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Lịch sử giao dịch',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final t = _transactions[index];
                final amount = (t['amount'] as num).toDouble();
                return ListTile(
                  leading: CircleAvatar(
                    child:
                        Text((t['category'] as String).substring(0, 1)),
                  ),
                  title: Text(t['category'] ?? ''),
                  subtitle: Text('${t['note'] ?? ''}\nNgày: ${t['date']}'),
                  isThreeLine: true,
                  trailing: Text(
                    amount.toStringAsFixed(0),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                );
              },
              childCount: _transactions.length,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToAddTransaction,
        child: const Icon(Icons.add),
      ),
    );
  }
}
