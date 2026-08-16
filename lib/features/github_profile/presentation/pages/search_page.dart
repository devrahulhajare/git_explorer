import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/widgets/status_message.dart';
import '../../../repositories/presentation/pages/repositories_page.dart';
import '../../domain/repositories/github_profile_repository.dart';
import '../bloc/profile_bloc.dart';
import '../cubit/recent_searches_cubit.dart';
import '../widgets/profile_card.dart';
import '../widgets/recent_searches.dart';
import '../widgets/search_input.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProfileBloc(repository: context.read<GitHubProfileRepository>()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String username) {
    final trimmed = username.trim();
    if (trimmed.isEmpty) return;
    _controller.text = trimmed;
    _controller.selection = TextSelection.collapsed(offset: trimmed.length);
    context.read<ProfileBloc>().add(SearchProfile(trimmed));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 600 ? 32.0 : 16.0;

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                16,
                horizontalPadding,
                16,
              ),
              child: Column(
                children: [
                  SearchInput(controller: _controller, onSearch: _search),
                  BlocBuilder<RecentSearchesCubit, RecentSearchesState>(
                    buildWhen: (previous, current) =>
                        previous.usernames != current.usernames,
                    builder: (context, recentState) {
                      if (recentState.usernames.isEmpty) {
                        return const SizedBox(height: 24);
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 16),
                        child: RecentSearches(
                          usernames: recentState.usernames,
                          onSelected: _search,
                          onClear: () {
                            context
                                .read<RecentSearchesCubit>()
                                .clearRecentSearches();
                          },
                        ),
                      );
                    },
                  ),
                  Expanded(
                    child: BlocConsumer<ProfileBloc, ProfileState>(
                      listenWhen: (previous, current) =>
                          current is ProfileLoading ||
                          current is ProfileSuccess,
                      listener: (context, state) {
                        if (state is ProfileLoading) {
                          FocusScope.of(context).unfocus();
                        }
                        if (state is ProfileSuccess) {
                          context.read<RecentSearchesCubit>().addSearch(
                            state.user.login,
                          );
                        }
                      },
                      builder: (context, state) {
                        return switch (state) {
                          ProfileInitial() => const _EmptyState(),
                          ProfileLoading() => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          ProfileSuccess(:final user) => SingleChildScrollView(
                            child: ProfileCard(
                              user: user,
                              onTap: () {
                                Navigator.of(
                                  context,
                                ).push(RepositoriesPage.route(user.login));
                              },
                            ),
                          ),
                          ProfileError() => _ErrorState(
                            error: state,
                            onRetry: () => _search(_controller.text),
                          ),
                        };
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return StatusMessage(
      icon: Icons.travel_explore_rounded,
      iconColor: Theme.of(context).colorScheme.primary,
      title: 'Find a GitHub profile',
      message: AppConstants.appTagline,
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});

  final ProfileError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (:icon, :title) = _presentationFor(error.type);

    return StatusMessage(
      icon: icon,
      iconColor: colorScheme.error,
      title: title,
      message: error.message,
      action: Tooltip(
        message: 'Retry search',
        child: FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retry'),
        ),
      ),
    );
  }

  ({IconData icon, String title}) _presentationFor(AppErrorType type) {
    return switch (type) {
      AppErrorType.userNotFound => (
        icon: Icons.person_off_outlined,
        title: 'User not found',
      ),
      AppErrorType.network || AppErrorType.timeout => (
        icon: Icons.wifi_off_rounded,
        title: 'Network error',
      ),
      AppErrorType.unexpected => (
        icon: Icons.error_outline_rounded,
        title: 'Something went wrong',
      ),
    };
  }
}
