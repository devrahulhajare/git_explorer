part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

final class SearchProfile extends ProfileEvent {
  const SearchProfile(this.username);

  final String username;

  @override
  List<Object?> get props => [username];
}
