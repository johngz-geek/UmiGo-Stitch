import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/repositories/wallet_repository.dart';

@LazySingleton(as: WalletRepository)
class WalletMockRepositoryImpl implements WalletRepository {
  final _wallet = WalletEntity(
    coins: 1250,
    diamonds: 340,
    transactions: [
      TransactionEntity(
        id: 't1',
        title: 'Daily Login Bonus',
        amount: 50,
        isIncome: true,
        date: DateTime.now().subtract(const Duration(days: 1)),
        currencyType: CurrencyType.coin,
      ),
      TransactionEntity(
        id: 't2',
        title: 'Gift Purchase',
        amount: 120,
        isIncome: false,
        date: DateTime.now().subtract(const Duration(days: 2)),
        currencyType: CurrencyType.coin,
      ),
      TransactionEntity(
        id: 't3',
        title: 'Task Reward',
        amount: 200,
        isIncome: true,
        date: DateTime.now().subtract(const Duration(days: 3)),
        currencyType: CurrencyType.coin,
      ),
      TransactionEntity(
        id: 't4',
        title: 'Voice Call Tip',
        amount: 75,
        isIncome: true,
        date: DateTime.now().subtract(const Duration(days: 4)),
        currencyType: CurrencyType.diamond,
      ),
      TransactionEntity(
        id: 't5',
        title: 'Store Purchase',
        amount: 300,
        isIncome: false,
        date: DateTime.now().subtract(const Duration(days: 5)),
        currencyType: CurrencyType.diamond,
      ),
      TransactionEntity(
        id: 't6',
        title: 'Referral Bonus',
        amount: 500,
        isIncome: true,
        date: DateTime.now().subtract(const Duration(days: 6)),
        currencyType: CurrencyType.coin,
      ),
    ],
  );

  @override
  Future<Either<Failure, WalletEntity>> getWallet() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Right(_wallet);
  }
}
