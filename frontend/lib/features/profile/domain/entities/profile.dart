import 'package:equatable/equatable.dart';

class Profile extends Equatable {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? avatarUrl;
  final String? city;
  final StyleProfile? styleProfile;

  const Profile({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.avatarUrl,
    this.city,
    this.styleProfile,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'],
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      avatarUrl: json['avatarUrl'],
      city: json['city'],
      styleProfile: json['styleProfile'] != null
          ? StyleProfile.fromJson(json['styleProfile'])
          : null,
    );
  }

  @override
  List<Object?> get props => [id, email, firstName, lastName];
}

class StyleProfile extends Equatable {
  final String id;
  final List<String> preferredStyles;
  final List<String> preferredColors;
  final List<String> sizes;
  final String defaultMood;
  final bool preferComfort;
  final bool avoidRepetition;

  const StyleProfile({
    required this.id,
    this.preferredStyles = const [],
    this.preferredColors = const [],
    this.sizes = const [],
    this.defaultMood = 'Relaxed',
    this.preferComfort = false,
    this.avoidRepetition = true,
  });

  factory StyleProfile.fromJson(Map<String, dynamic> json) {
    return StyleProfile(
      id: json['id'],
      preferredStyles: List<String>.from(json['preferredStyles'] ?? []),
      preferredColors: List<String>.from(json['preferredColors'] ?? []),
      sizes: List<String>.from(json['sizes'] ?? []),
      defaultMood: json['defaultMood']?.toString() ?? 'Relaxed',
      preferComfort: json['preferComfort'] ?? false,
      avoidRepetition: json['avoidRepetition'] ?? true,
    );
  }

  @override
  List<Object?> get props => [id, preferredStyles, preferredColors];
}
