import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_event.dart';
import '../models/transaction_model.dart';
import 'package:intl/intl.dart'; // Import paket intl untuk format tanggal

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  // Controller untuk menangkap input teks
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  
  // State lokal untuk form
  TransactionType _selectedType = TransactionType.expense;
  String _selectedCategory = 'Makan';
  DateTime _selectedDate = DateTime.now();  // Daftar kategori sesuai mockup proposal
  final List<String> _categories = ['Makan', 'Transport', 'Hiburan', 'Kuliah', 'Kos', 'Lainnya'];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _saveTransaction() {
    // Validasi sederhana
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah nominal harus diisi!')),
      );
      return;
    }

    // Membentuk objek data baru
    final newTx = TransactionModel(
      id: DateTime.now().toString(), // Bikin ID unik sementara pakai waktu saat ini
      category: _selectedCategory,
      amount: double.parse(_amountController.text),
      date: _selectedDate,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      type: _selectedType,
    );

    // Mengirim event ke BLoC agar data disimpan
    context.read<TransactionBloc>().add(AddTransaction(newTx));

    // Kembali ke halaman sebelumnya (Dashboard) setelah menyimpan
    Navigator.pop(context);
  }

  // Fungsi untuk menampilkan date picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020), // Batas awal tahun yang bisa dipilih
      lastDate: DateTime.now(),   // Batas akhir adalah hari ini
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('TAMBAH TRANSAKSI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Tombol Pilihan Pemasukan / Pengeluaran
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedType == TransactionType.income ? Colors.green : Colors.grey.shade200,
                      foregroundColor: _selectedType == TransactionType.income ? Colors.white : Colors.black,
                    ),
                    onPressed: () => setState(() => _selectedType = TransactionType.income),
                    child: const Text('Pemasukan'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedType == TransactionType.expense ? Colors.redAccent : Colors.grey.shade200,
                      foregroundColor: _selectedType == TransactionType.expense ? Colors.white : Colors.black,
                    ),
                    onPressed: () => setState(() => _selectedType = TransactionType.expense),
                    child: const Text('Pengeluaran'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 2. Input Nominal
            const Text('Jumlah (Rp)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                hintText: '0',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            const SizedBox(height: 24),

            // 3. Pilihan Kategori (Choice Chips)
            const Text('Kategori', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              children: _categories.map((category) {
                return ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedCategory = category);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // 4. Pilihan Tanggal
            const Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _selectDate(context),
              child: InputDecorator(
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                child: Text(DateFormat('d MMMM yyyy').format(_selectedDate)),
              ),
            ),
            const SizedBox(height: 24),

            // 4. Input Catatan Opsional
            const Text('Catatan (opsional)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                hintText: 'Tambahkan catatan...',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            const SizedBox(height: 40),

            // 5. Tombol Simpan
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saveTransaction,
                icon: const Icon(Icons.save),
                label: const Text('SIMPAN TRANSAKSI', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}