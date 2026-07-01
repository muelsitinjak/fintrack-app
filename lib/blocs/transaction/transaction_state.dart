import 'package:equatable/equatable.dart';
import '../../models/transaction_model.dart';

// Abstract class sebagai pondasi untuk semua state transaksi
abstract class TransactionState extends Equatable {
  const TransactionState();
  
  @override
  List<Object> get props => [];
}

// State awal sebelum ada aksi apapun
class TransactionInitial extends TransactionState {}

// State ketika sistem sedang memproses/memuat data
class TransactionLoading extends TransactionState {}

// State ketika data transaksi berhasil dimuat dan siap ditampilkan
class TransactionLoaded extends TransactionState {
  final List<TransactionModel> transactions;

  const TransactionLoaded(this.transactions);

  @override
  List<Object> get props => [transactions];
}

// State ketika terjadi kesalahan (error) saat memproses data
class TransactionError extends TransactionState {
  final String message;

  const TransactionError(this.message);

  @override
  List<Object> get props => [message];
}