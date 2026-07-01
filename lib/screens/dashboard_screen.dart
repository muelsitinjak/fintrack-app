import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_state.dart';
import '../models/transaction_model.dart'; // Import ini yang sebelumnya tertinggal
import 'add_transaction_screen.dart';
import 'statistics_screen.dart';
import 'bill_reminder_screen.dart';
import 'budget_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('FINTRACK', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBalanceCard(),
            const SizedBox(height: 24),
            _buildExpenseCategories(),
            const SizedBox(height: 24),
            _buildRecentTransactions(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  Widget _buildBalanceCard() {
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        double balance = 0;
        double income = 0;
        double expense = 0;

        if (state is TransactionLoaded) {
          for (var tx in state.transactions) {
            if (tx.type == TransactionType.income) {
              income += tx.amount;
              balance += tx.amount;
            } else {
              expense += tx.amount;
              balance -= tx.amount;
            }
          }
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, spreadRadius: 2)]
          ),
          child: Column(
            children: [
              const Text('Saldo Bulan Ini', style: TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 8),
              Text('Rp ${balance.toStringAsFixed(0)}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const Padding(padding: EdgeInsets.symmetric(vertical: 16.0), child: Divider()),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildIncomeExpenseInfo(title: 'Pemasukan', amount: 'Rp ${income.toStringAsFixed(0)}', icon: Icons.arrow_drop_up, color: Colors.green),
                  _buildIncomeExpenseInfo(title: 'Pengeluaran', amount: 'Rp ${expense.toStringAsFixed(0)}', icon: Icons.arrow_drop_down, color: Colors.red),
                ],
              )
            ],
          ),
        );
      }
    );
  }

  Widget _buildIncomeExpenseInfo({required String title, required String amount, required IconData icon, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [Icon(icon, color: color), Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12))],
        ),
        const SizedBox(height: 4),
        Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildExpenseCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Pengeluaran per Kategori', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        BlocBuilder<TransactionBloc, TransactionState>(
          builder: (context, state) {
            Map<String, double> categoryTotals = {
              'Makan': 0, 'Transport': 0, 'Hiburan': 0, 'Kuliah': 0,
            };

            if (state is TransactionLoaded) {
              for (var tx in state.transactions) {
                if (tx.type == TransactionType.expense) {
                  if (categoryTotals.containsKey(tx.category)) {
                    categoryTotals[tx.category] = categoryTotals[tx.category]! + tx.amount;
                  } else {
                    categoryTotals[tx.category] = tx.amount;
                  }
                }
              }
            }

            return Column(
              children: categoryTotals.entries.map((entry) {
                IconData icon = Icons.category;
                Color color = Colors.grey;

                if (entry.key == 'Makan') { icon = Icons.restaurant; color = Colors.redAccent; }
                else if (entry.key == 'Transport') { icon = Icons.directions_bus; color = Colors.blueAccent; }
                else if (entry.key == 'Hiburan') { icon = Icons.sports_esports; color = Colors.purpleAccent; }
                else if (entry.key == 'Kuliah') { icon = Icons.menu_book; color = Colors.green; }
                else if (entry.key == 'Kos') { icon = Icons.home; color = Colors.orange; }

                return _buildCategoryItem(icon: icon, color: color, title: entry.key, amount: 'Rp ${entry.value.toStringAsFixed(0)}');
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCategoryItem({required IconData icon, required Color color, required String title, required String amount}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [Icon(icon, color: color, size: 20), const SizedBox(width: 12), Text(title, style: const TextStyle(fontSize: 14))],
          ),
          Text(amount, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Transaksi Terakhir', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        BlocBuilder<TransactionBloc, TransactionState>(
          builder: (context, state) {
            if (state is TransactionLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is TransactionLoaded) {
              if (state.transactions.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32.0),
                  child: Center(
                    child: Text('Belum ada transaksi.\nSilakan tambah transaksi baru.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                  ),
                );
              }
              
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.transactions.length,
                itemBuilder: (context, index) {
                  final tx = state.transactions[index];
                  final amountString = (tx.type == TransactionType.income ? '+' : '-') + 'Rp ${tx.amount.toStringAsFixed(0)}';
                  
                  return _buildTransactionItem(
                    title: tx.category, 
                    amount: amountString, 
                    isIncome: tx.type == TransactionType.income
                  );
                },
              );
            } else if (state is TransactionError) {
              return Text(state.message, style: const TextStyle(color: Colors.red));
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildTransactionItem({required String title, required String amount, required bool isIncome}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 14)),
          Text(amount, style: TextStyle(fontSize: 14, color: isIncome ? Colors.green : Colors.grey, fontWeight: isIncome ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      onTap: (index) {
        if (index == 1) { 
          Navigator.push(context, MaterialPageRoute(builder: (context) => const StatisticsScreen()));
        } else if (index == 2) { 
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddTransactionScreen()));
        } else if (index == 3) { 
          Navigator.push(context, MaterialPageRoute(builder: (context) => const BillReminderScreen()));
        } else if (index == 4) { 
          Navigator.push(context, MaterialPageRoute(builder: (context) => const BudgetScreen()));
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
        BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Statistik'),
        BottomNavigationBarItem(icon: Icon(Icons.add_circle, color: Colors.blue, size: 36), label: 'Tambah'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Tagihan'),
        BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Budget'), 
      ],
    );
  }
}