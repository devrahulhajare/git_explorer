import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:git_explorer/app.dart';
import 'package:git_explorer/core/constants/app_constants.dart';

void main() {
  testWidgets('app launches with search empty state', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(GitExplorerApp(sharedPreferences: prefs));

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Find a GitHub profile'), findsOneWidget);
  });
}
