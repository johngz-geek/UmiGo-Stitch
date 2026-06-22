import 'package:equatable/equatable.dart';

class WalletEntity extends Equatable {
  final int coins;
  final int diamonds;
  final List<TransactionEntity> transactions;

  const WalletEntity({
    required this.coins,
    required this.diamonds,
    required this.transactions,
  });

  @override
  List<Object?> get props => [coins, diamonds, transactions];
}

class TransactionEntity extends Equatable {
  final String id;
  final String title;
  final int amount;
  final bool isIncome;
  final DateTime date;

  const TransactionEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.date,
  });

  @override
  List<Object?> get props => [id, title, amount, isIncome, date];
}
