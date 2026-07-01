import 'package:equatable/equatable.dart';
import '../../models/transaction_model.dart';

// Abstract class sebagai pondasi untuk semua event transaksi
abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object> get props => [];
}

// Event saat aplikasi pertama kali memuat data transaksi
class LoadTransactions extends TransactionEvent {}

// Event saat pengguna menyimpan transaksi baru dari form
class AddTransaction extends TransactionEvent {
  final TransactionModel transaction;

  const AddTransaction(this.transaction);

  @override
  List<Object> get props => [transaction];
}

// Event saat pengguna menghapus transaksi
class DeleteTransaction extends TransactionEvent {
  final String id;

  const DeleteTransaction(this.id);

  @override
  List<Object> get props => [id];
}