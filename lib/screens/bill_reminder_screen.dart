import 'package:flutter/material.dart';

class BillReminderScreen extends StatelessWidget {
  const BillReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('TAGIHAN & REMINDER', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian Tagihan Jatuh Tempo
            Row(
              children: const [
                Icon(Icons.warning_amber_rounded, color: Colors.orange),
                SizedBox(width: 8),
                Text('Tagihan Jatuh Tempo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            _buildBillCard(title: 'Kos Bulanan', amount: 'Rp ', dueDate: 'Besok', indicatorColor: Colors.red),
            _buildBillCard(title: 'Listrik', amount: 'Rp ', dueDate: '3 hari lagi', indicatorColor: Colors.orange),
            _buildBillCard(title: 'Internet', amount: 'Rp ', dueDate: '7 hari lagi', indicatorColor: Colors.green),
            
            const SizedBox(height: 32),
            
            // Bagian Sudah Dibayar
            Row(
              children: const [
                Icon(Icons.check_box, color: Colors.green),
                SizedBox(width: 8),
                Text('Sudah Dibayar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            _buildPaidBillItem(title: 'Pulsa', amount: 'Rp '),
            _buildPaidBillItem(title: 'Streaming', amount: 'Rp '),

            const SizedBox(height: 40),

            // Tombol Tambah Tagihan Baru
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  // Nantinya bisa diarahkan ke form tambah tagihan
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fitur tambah tagihan akan segera hadir!')),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Tambah Tagihan Baru'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue,
                  side: const BorderSide(color: Colors.blue),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Komponen visual untuk Tagihan yang belum dibayar
  Widget _buildBillCard({required String title, required String amount, required String dueDate, required Color indicatorColor}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 5,
            spreadRadius: 1,
          )
        ]
      ),
      child: Row(
        children: [
          // Garis warna indikator di sebelah kiri
          Container(
            width: 6,
            height: 80,
            decoration: BoxDecoration(
              color: indicatorColor,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(amount, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  Text(dueDate, style: TextStyle(color: indicatorColor, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Komponen visual untuk Tagihan yang sudah dibayar
  Widget _buildPaidBillItem({required String title, required String amount}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          const Icon(Icons.receipt_long, color: Colors.grey, size: 20),
          const SizedBox(width: 12),
          Text('$title - $amount', style: const TextStyle(fontSize: 14, color: Colors.grey, decoration: TextDecoration.lineThrough)),
        ],
      ),
    );
  }
}