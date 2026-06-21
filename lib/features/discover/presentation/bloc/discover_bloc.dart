// lib/features/discover/presentation/bloc/discover_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_nearby_rooms.dart';
import '../../domain/usecases/get_quick_chat_matches.dart';
import '../../domain/usecases/start_voice_match.dart';
import 'discover_event.dart';
import 'discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  final GetNearbyRoomsUseCase _getNearbyRooms;
  final StartVoiceMatchUseCase _startVoiceMatch;
  final GetQuickChatMatchesUseCase _getQuickChatMatches;

  DiscoverBloc({
    required GetNearbyRoomsUseCase getNearbyRooms,
    required StartVoiceMatchUseCase startVoiceMatch,
    required GetQuickChatMatchesUseCase getQuickChatMatches,
  })  : _getNearbyRooms = getNearbyRooms,
        _startVoiceMatch = startVoiceMatch,
        _getQuickChatMatches = getQuickChatMatches,
        super(const DiscoverState()) {
    on<DiscoverEvent>(_onEvent);
  }

  Future<void> _onEvent(DiscoverEvent event, Emitter<DiscoverState> emit) async {
    await event.map(
      loadNearbyRooms: (e) async => _onLoadNearbyRooms(e, emit),
      categorySelected: (e) async => _onCategorySelected(e.category, emit),
      searchQueryChanged: (e) async => _onSearchQueryChanged(e.query, emit),
      startVoiceMatch: (_) async => _onStartVoiceMatch(emit),
      endVoiceMatch: (e) async => _onEndVoiceMatch(e.matchId, emit),
      loadQuickChatMatches: (_) async => _onLoadQuickChatMatches(emit),
      viewModeToggled: (_) async => _onViewModeToggled(emit),
    );
  }

  Future<void> _onLoadNearbyRooms(
    dynamic event,
    Emitter<DiscoverState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _getNearbyRooms(
      GetNearbyRoomsParams(
        lat: event.lat,
        lng: event.lng,
        category: event.category,
      ),
    );
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (rooms) => emit(state.copyWith(isLoading: false, rooms: rooms)),
    );
  }

  void _onCategorySelected(String category, Emitter<DiscoverState> emit) {
    emit(state.copyWith(selectedCategory: category));
  }

  void _onSearchQueryChanged(String query, Emitter<DiscoverState> emit) {
    emit(state.copyWith(searchQuery: query));
  }

  Future<void> _onStartVoiceMatch(Emitter<DiscoverState> emit) async {
    emit(state.copyWith(isVoiceMatching: true, errorMessage: ''));
    final result = await _startVoiceMatch(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(
        isVoiceMatching: false,
        errorMessage: failure.message,
      )),
      (match) => emit(state.copyWith(
        isVoiceMatching: false,
        voiceMatch: match,
      )),
    );
  }

  void _onEndVoiceMatch(String matchId, Emitter<DiscoverState> emit) {
    emit(state.copyWith(voiceMatch: null));
  }

  Future<void> _onLoadQuickChatMatches(Emitter<DiscoverState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _getQuickChatMatches(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (chats) => emit(state.copyWith(isLoading: false, quickChats: chats)),
    );
  }

  void _onViewModeToggled(Emitter<DiscoverState> emit) {
    final newMode =
        state.viewMode == DiscoverViewMode.list
            ? DiscoverViewMode.map
            : DiscoverViewMode.list;
    emit(state.copyWith(viewMode: newMode));
  }
}
