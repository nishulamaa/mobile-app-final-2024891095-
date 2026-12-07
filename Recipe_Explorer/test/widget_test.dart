import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:recipe_explorer/main.dart';

void main() {
  testWidgets('Recipe Explorer starts with bottom navigation', (tester) async {
    await tester.pumpWidget(const RecipeExplorerApp());

    expect(find.text('Recipe Explorer'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
  });

  testWidgets('About dialog shows student information', (tester) async {
    await tester.pumpWidget(const RecipeExplorerApp());
    await tester.tap(find.byTooltip('About'));
    await tester.pump();

    expect(find.text('About Recipe Explorer'), findsOneWidget);
    expect(find.text('Tamang Nischala'), findsOneWidget);
    expect(find.text('2024891095'), findsOneWidget);
  });

  testWidgets('Bottom navigation opens the search screen', (tester) async {
    await tester.pumpWidget(const RecipeExplorerApp());
    await tester.tap(find.text('Search'));
    await tester.pump();

    expect(find.text('Search meals by name'), findsOneWidget);
  });
}
