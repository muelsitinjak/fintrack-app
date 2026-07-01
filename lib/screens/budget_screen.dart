import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_state.dart';
import '../models/transaction_model.dart'; 

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  // Mengakses kotak setting yang baru (_v2)
  final Box _settingsBox = Hive.box('settings_v2');
  late double totalBudgetLimit;

  final Map<String, double> categoryLimits = const {
    'Makan': 600000,
    'Transport': 400000,
    'Hiburan': 200000,
    'Kuliah': 300000,
  };

  @override
  void initState() {
    super.initState();
    totalBudgetLimit = _settingsBox.get('totalBudget', defaultValue: 2000000.0);
  }

  void _showEditBudgetDialog() {
    TextEditingController budgetController = TextEditingController(text: totalBudgetLimit.toInt().toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Total Budget', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: budgetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Total Budget (Rp)', border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              onPressed: () {
                if (budgetController.text.isNotEmpty) {
                  double newBudget = double.parse(budgetController.text);
                  _settingsBox.put('totalBudget', newBudget);
                  setState(() { totalBudgetLimit = newBudget; });
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('BUDGET BULANAN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          double totalSpent = 0;
          Map<String, double> categorySpent = {
            'Makan': 0, 'Transport': 0, 'Hiburan': 0, 'Kuliah': 0,
          };

          if (state is TransactionLoaded) {
            for (var tx in state.transactions) {
              if (tx.type == TransactionType.expense) { 
                totalSpent += tx.amount;
                if (categorySpent.containsKey(tx.category)) {
                  categorySpent[tx.category] = categorySpent[tx.category]! + tx.amount;
                }
              }
            }
          }

          double remainingBudget = totalBudgetLimit - totalSpent;
          double totalProgress = totalBudgetLimit > 0 ? totalSpent / totalBudgetLimit : 0;
          if (totalProgress > 1.0) totalProgress = 1.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, spreadRadius: 2)]
                  ),
                  child: Column(
                    children: [
                      const Text('Total Budget Bulan Ini', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      const SizedBox(height: 8),
                      Text('Rp ${totalBudgetLimit.toStringAsFixed(0)}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        remainingBudget >= 0 ? 'Sisa: Rp ${remainingBudget.toStringAsFixed(0)}' : 'Overbudget: Rp ${(remainingBudget * -1).toStringAsFixed(0)}', 
                        style: TextStyle(color: remainingBudget >= 0 ? Colors.green : Colors.red, fontWeight: FontWeight.bold)
                      ),
                      const SizedBox(height: 20),
                      LinearProgressIndicator(
                        value: totalProgress, backgroundColor: Colors.grey.shade200, color: totalProgress > 0.8 ? Colors.redAccent : Colors.blue, minHeight: 8, borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 8),
                      Text(totalBudgetLimit > 0 ? '${(totalSpent / totalBudgetLimit * 100).toStringAsFixed(1)}% terpakai' : '0% terpakai', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const Text('Kategori:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildBudgetCategory(title: 'Makan', icon: Icons.restaurant, spent: categorySpent['Makan']!, limit: categoryLimits['Makan']!, color: Colors.redAccent),
                _buildBudgetCategory(title: 'Transport', icon: Icons.directions_bus, spent: categorySpent['Transport']!, limit: categoryLimits['Transport']!, color: Colors.blueAccent),
                _buildBudgetCategory(title: 'Hiburan', icon: Icons.sports_esports, spent: categorySpent['Hiburan']!, limit: categoryLimits['Hiburan']!, color: Colors.purpleAccent),
                _buildBudgetCategory(title: 'Kuliah', icon: Icons.menu_book, spent: categorySpent['Kuliah']!, limit: categoryLimits['Kuliah']!, color: Colors.green),
                const SizedBox(height: 40),
                Center(
                  child: TextButton.icon(
                    onPressed: _showEditBudgetDialog,
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    label: const Text('Edit Budget', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildBudgetCategory({required String title, required IconData icon, required double spent, required double limit, required Color color}) {
    double progress = limit > 0 ? spent / limit : 0;
    if (progress > 1.0) progress = 1.0; 
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [Icon(icon, color: color, size: 20), const SizedBox(width: 12), Text(title, style: const TextStyle(fontWeight: FontWeight.bold))]),
              Text('Rp ${(spent/1000).toStringAsFixed(0)}k / Rp ${(limit/1000).toStringAsFixed(0)}k', style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: progress, backgroundColor: Colors.grey.shade100, color: progress > 0.8 ? Colors.orange : color, minHeight: 6, borderRadius: BorderRadius.circular(4)),
        ],
      ),
    );
  }
}