// lib/features/discover/presentation/bloc/discover_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'discover_event.freezed.dart';

@freezed
class DiscoverEvent with _$DiscoverEvent {
  const factory DiscoverEvent.loadNearbyRooms({
    required double lat,
    required double lng,
    String? category,
  }) = _LoadNearbyRooms;

  const factory DiscoverEvent.categorySelected(String category) =
      _CategorySelected;

  const factory DiscoverEvent.searchQueryChanged(String query) =
      _SearchQueryChanged;

  const factory DiscoverEvent.startVoiceMatch() = _StartVoiceMatch;

  const factory DiscoverEvent.endVoiceMatch(String matchId) = _EndVoiceMatch;

  const factory DiscoverEvent.loadQuickChatMatches() = _LoadQuickChatMatches;

  const factory DiscoverEvent.viewModeToggled() = _ViewModeToggled;
}
