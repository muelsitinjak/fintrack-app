import 'package:hive/hive.dart';

// Kita gunakan enum untuk menghindari salah ketik (typo) saat membedakan jenis transaksi
@HiveType(typeId: 2)
enum TransactionType {

  @HiveField(0)
  income,
  @HiveField(1)
  expense
}

@HiveType(typeId: 0)
class TransactionModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String category; // Contoh: Makan, Transport, Hiburan, Kuliah
  @HiveField(2)
  final double amount;
  @HiveField(3)
  final DateTime date;
  @HiveField(4)
  final String? note; // Menggunakan '?' karena catatan bersifat opsional
  @HiveField(5)
  final TransactionType type;

  TransactionModel({
    required this.id,
    required this.category,
    required this.amount,
    required this.date,
    this.note,
    required this.type,
  });

  // Fungsi tambahan (berguna nanti saat kita menyimpan data ke SQLite/Hive)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
      'type': type == TransactionType.income ? 'income' : 'expense',
    };
  }

  // Fungsi untuk mengubah data dari Database kembali menjadi bentuk Model
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      category: map['category'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      note: map['note'],
      type: map['type'] == 'income' 
          ? TransactionType.income 
          : TransactionType.expense,
    );
  }
}