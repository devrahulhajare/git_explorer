import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/bloc_transformers.dart';
import '../../domain/entities/github_user.dart';
import '../../domain/repositories/github_profile_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({required this.repository}) : super(const ProfileInitial()) {
    on<SearchProfile>(_onSearchProfile, transformer: restartable());
  }

  final GitHubProfileRepository repository;

  Future<void> _onSearchProfile(
    SearchProfile event,
    Emitter<ProfileState> emit,
  ) async {
    final username = event.username.trim();

    if (username.isEmpty) {
      emit(const ProfileError('Please enter a GitHub username.'));
      return;
    }

    emit(const ProfileLoading());

    try {
      final user = await repository.getUser(username);
      if (emit.isDone) return;
      emit(ProfileSuccess(user));
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(ProfileError(error.message, type: error.type));
    } catch (_) {
      if (emit.isDone) return;
      emit(const ProfileError('An unexpected error occurred.'));
    }
  }
}
