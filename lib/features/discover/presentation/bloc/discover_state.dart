// lib/features/discover/presentation/bloc/discover_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/room_entity.dart';

part 'discover_state.freezed.dart';

enum DiscoverViewMode { list, map }

@freezed
class DiscoverState with _$DiscoverState {
  const factory DiscoverState({
    @Default(false) bool isLoading,
    @Default([]) List<RoomEntity> rooms,
    @Default('') String selectedCategory,
    @Default('') String searchQuery,
    @Default('') String errorMessage,
    VoiceMatchEntity? voiceMatch,
    @Default(false) bool isVoiceMatching,
    @Default([]) List<QuickChatEntity> quickChats,
    @Default(DiscoverViewMode.list) DiscoverViewMode viewMode,
  }) = _DiscoverState;
}
