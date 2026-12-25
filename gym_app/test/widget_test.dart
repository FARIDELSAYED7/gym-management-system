import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_management/core/theme/app_colors.dart';
import 'package:gym_management/core/theme/app_theme.dart';
import 'package:gym_management/main.dart';
import 'package:gym_management/shared/widgets/app_text_field.dart';

void main() {
  testWidgets('App renders config screen when env missing', (WidgetTester tester) async {
    await tester.pumpWidget(const GymApp(supabaseReady: false, initError: 'Missing config'));
    expect(find.text('Setup required'), findsOneWidget);
  });

  test('all theme text styles have an explicit, readable color', () {
    final theme = AppTheme.light;
    for (final style in [
      theme.textTheme.displayLarge,
      theme.textTheme.displayMedium,
      theme.textTheme.displaySmall,
      theme.textTheme.headlineLarge,
      theme.textTheme.headlineMedium,
      theme.textTheme.headlineSmall,
      theme.textTheme.titleLarge,
      theme.textTheme.titleMedium,
      theme.textTheme.titleSmall,
      theme.textTheme.bodyLarge,
      theme.textTheme.bodyMedium,
      theme.textTheme.bodySmall,
      theme.textTheme.labelLarge,
      theme.textTheme.labelMedium,
      theme.textTheme.labelSmall,
    ]) {
      expect(style!.color, isNotNull, reason: 'Every TextTheme style must set a color');
    }
    expect(theme.textTheme.bodyLarge?.color, AppColors.text);
  });

  testWidgets('text field input text is dark and readable', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: const Scaffold(body: AppTextField(label: 'Email', hint: 'name@example.com')),
    ));
    final input = tester.widget<EditableText>(find.byType(EditableText));
    expect(input.style.color, AppColors.text);
  });
}
