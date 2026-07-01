import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import 'transaction_event.dart';
import 'transaction_state.dart';
import '../../models/transaction_model.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  // Mengakses kotak yang baru (_v2)
  final Box _transactionBox = Hive.box('transactions_v2');

  TransactionBloc() : super(TransactionInitial()) {
    
    on<LoadTransactions>((event, emit) {
      emit(TransactionLoading());
      try {
        List<TransactionModel> loadedTransactions = [];
        for (var i = 0; i < _transactionBox.length; i++) {
          final dataString = _transactionBox.getAt(i) as String;
          final Map<String, dynamic> dataMap = json.decode(dataString);
          loadedTransactions.add(TransactionModel.fromMap(dataMap));
        }
        emit(TransactionLoaded(loadedTransactions));
      } catch (e) {
        emit(const TransactionError("Gagal memuat data dari memori"));
      }
    });

    on<AddTransaction>((event, emit) async {
      try {
        final String dataString = json.encode(event.transaction.toMap());
        await _transactionBox.add(dataString); 
        add(LoadTransactions()); 
      } catch (e) {
        emit(const TransactionError("Gagal menyimpan transaksi"));
      }
    });

    on<DeleteTransaction>((event, emit) async {
      try {
        for (var i = 0; i < _transactionBox.length; i++) {
          final dataString = _transactionBox.getAt(i) as String;
          final dataMap = json.decode(dataString);
          if (dataMap['id'] == event.id) {
            await _transactionBox.deleteAt(i);
            break;
          }
        }
        add(LoadTransactions());
      } catch (e) {
        emit(const TransactionError("Gagal menghapus transaksi"));
      }
    });
  }
}