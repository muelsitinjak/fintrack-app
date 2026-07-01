import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_state.dart';
import '../models/transaction_model.dart';
import 'package:intl/intl.dart'; // Import paket intl untuk format angka

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('STATISTIK', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TransactionLoaded) {
            // Filter hanya data pengeluaran
            final expenses = state.transactions.where((tx) => tx.type == TransactionType.expense).toList();
            
            if (expenses.isEmpty) {
              return const Center(child: Text('Belum ada data pengeluaran bulan ini.'));
            }

            // Menghitung total pengeluaran per kategori
            Map<String, double> categoryTotals = {};
            double totalExpense = 0;
            
            for (var tx in expenses) {
              categoryTotals[tx.category] = (categoryTotals[tx.category] ?? 0) + tx.amount;
              totalExpense += tx.amount;
            }

            // Formatter untuk mata uang Rupiah
            final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const Text('Total Pengeluaran Bulan Ini', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text( 
                    currencyFormatter.format(totalExpense),
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.redAccent)
                  ),
                  const SizedBox(height: 40),
                  
                  // Visualisasi Pie Chart
                  SizedBox(
                    height: 250,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 50,
                        sections: _buildPieChartSections(categoryTotals, totalExpense),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Legend (Keterangan Warna)
                  _buildLegend(categoryTotals, currencyFormatter),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  // Fungsi untuk membentuk potongan diagram
  List<PieChartSectionData> _buildPieChartSections(Map<String, double> categoryTotals, double totalExpense) {
    final colors = {
      'Makan': Colors.redAccent,
      'Transport': Colors.blueAccent,
      'Hiburan': Colors.purpleAccent,
      'Kuliah': Colors.green,
      'Kos': Colors.orange,
      'Lainnya': Colors.grey,
    };

    return categoryTotals.entries.map((entry) {
      final percentage = (entry.value / totalExpense) * 100;
      return PieChartSectionData(
        color: colors[entry.key] ?? Colors.black,
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  // Fungsi untuk membuat keterangan warna di bawah diagram
  Widget _buildLegend(Map<String, double> categoryTotals, NumberFormat formatter) {
    final colors = {
      'Makan': Colors.redAccent,
      'Transport': Colors.blueAccent,
      'Hiburan': Colors.purpleAccent,
      'Kuliah': Colors.green,
      'Kos': Colors.orange,
      'Lainnya': Colors.grey,
    };

    return Column(
      children: categoryTotals.keys.map((category) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            children: [
              Container(width: 16, height: 16, color: colors[category] ?? Colors.black),
              const SizedBox(width: 8),
              Text(category, style: const TextStyle(fontSize: 14)),
              const Spacer(),
              Text(formatter.format(categoryTotals[category]), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        );
      }).toList(),
    );
  }
}