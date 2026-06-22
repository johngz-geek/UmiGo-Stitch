import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/repositories/wallet_repository.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

@injectable
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final WalletRepository _walletRepository;

  WalletBloc({
    required WalletRepository walletRepository,
  })  : _walletRepository = walletRepository,
        super(const WalletState()) {
    on<WalletEvent>(_onEvent);
  }

  Future<void> _onEvent(WalletEvent event, Emitter<WalletState> emit) async {
    await event.map(
      loadWallet: (_) async => _onLoadWallet(emit),
    );
  }

  Future<void> _onLoadWallet(Emitter<WalletState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _walletRepository.getWallet();
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (wallet) => emit(state.copyWith(
        isLoading: false,
        wallet: wallet,
        transactions: wallet.transactions,
      )),
    );
  }
}
