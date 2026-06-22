import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  final String id;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final String? frameUrl;
  final String? bio;
  final String? voiceBioUrl;
  final String? gender;
  final DateTime? birthDate;
  final String? location;
  final bool isOnline;
  final int followers;
  final int following;
  final int likes;
  final int charmLevel;
  final int battleLevel;
  final int charmXp;
  final int battleXp;
  final int coins;
  final int diamonds;

  const ProfileEntity({
    required this.id,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.frameUrl,
    this.bio,
    this.voiceBioUrl,
    this.gender,
    this.birthDate,
    this.location,
    this.isOnline = false,
    this.followers = 0,
    this.following = 0,
    this.likes = 0,
    this.charmLevel = 1,
    this.battleLevel = 1,
    this.charmXp = 0,
    this.battleXp = 0,
    this.coins = 0,
    this.diamonds = 0,
  });

  ProfileEntity copyWith({
    String? id,
    String? username,
    String? displayName,
    String? avatarUrl,
    String? frameUrl,
    String? bio,
    String? voiceBioUrl,
    String? gender,
    DateTime? birthDate,
    String? location,
    bool? isOnline,
    int? followers,
    int? following,
    int? likes,
    int? charmLevel,
    int? battleLevel,
    int? charmXp,
    int? battleXp,
    int? coins,
    int? diamonds,
  }) {
    return ProfileEntity(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      frameUrl: frameUrl ?? this.frameUrl,
      bio: bio ?? this.bio,
      voiceBioUrl: voiceBioUrl ?? this.voiceBioUrl,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      location: location ?? this.location,
      isOnline: isOnline ?? this.isOnline,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      likes: likes ?? this.likes,
      charmLevel: charmLevel ?? this.charmLevel,
      battleLevel: battleLevel ?? this.battleLevel,
      charmXp: charmXp ?? this.charmXp,
      battleXp: battleXp ?? this.battleXp,
      coins: coins ?? this.coins,
      diamonds: diamonds ?? this.diamonds,
    );
  }

  @override
  List<Object?> get props => [
        id, username, displayName, avatarUrl, frameUrl, bio, voiceBioUrl,
        gender, birthDate, location, isOnline, followers, following, likes,
        charmLevel, battleLevel, charmXp, battleXp, coins, diamonds,
      ];
}
