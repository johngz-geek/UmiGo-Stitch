import 'package:equatable/equatable.dart';

enum CurrencyType { coin, diamond }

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
  final CurrencyType currencyType;

  const TransactionEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.date,
    this.currencyType = CurrencyType.coin,
  });

  TransactionEntity copyWith({
    String? id,
    String? title,
    int? amount,
    bool? isIncome,
    DateTime? date,
    CurrencyType? currencyType,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      isIncome: isIncome ?? this.isIncome,
      date: date ?? this.date,
      currencyType: currencyType ?? this.currencyType,
    );
  }

  @override
  List<Object?> get props => [id, title, amount, isIncome, date, currencyType];
}
