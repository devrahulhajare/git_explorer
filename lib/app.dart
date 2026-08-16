import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'features/github_profile/data/datasources/recent_searches_local_data_source.dart';
import 'features/github_profile/data/repositories/github_profile_repository_impl.dart';
import 'features/github_profile/domain/repositories/github_profile_repository.dart';
import 'features/github_profile/presentation/cubit/recent_searches_cubit.dart';
import 'features/github_profile/presentation/pages/search_page.dart';
import 'features/repositories/data/repositories/github_repository_impl.dart';
import 'features/repositories/domain/repositories/github_repository.dart';

class GitExplorerApp extends StatelessWidget {
  const GitExplorerApp({super.key, required this.sharedPreferences});

  final SharedPreferences sharedPreferences;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<DioClient>(create: (_) => DioClient()),
        RepositoryProvider<GitHubProfileRepository>(
          create: (context) =>
              GitHubProfileRepositoryImpl(dioClient: context.read<DioClient>()),
        ),
        RepositoryProvider<GitHubReposRepository>(
          create: (context) =>
              GitHubRepositoryImpl(dioClient: context.read<DioClient>()),
        ),
        RepositoryProvider<RecentSearchesLocalDataSource>(
          create: (_) =>
              RecentSearchesLocalDataSource(preferences: sharedPreferences),
        ),
      ],
      child: BlocProvider(
        create: (context) => RecentSearchesCubit(
          dataSource: context.read<RecentSearchesLocalDataSource>(),
        )..load(),
        child: MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const SearchPage(),
        ),
      ),
    );
  }
}
