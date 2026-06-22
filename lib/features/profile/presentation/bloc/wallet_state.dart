import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/wallet_entity.dart';

part 'wallet_state.freezed.dart';

@freezed
class WalletState with _$WalletState {
  const factory WalletState({
    @Default(false) bool isLoading,
    WalletEntity? wallet,
    List<TransactionEntity>? transactions,
    @Default('') String errorMessage,
  }) = _WalletState;
}
