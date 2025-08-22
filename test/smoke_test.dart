import 'package:flutter_test/flutter_test.dart';
import 'package:hairstyle_app/app/theme.dart';

void main() {
  test('theme builds', () {
    final theme = buildDarkTheme();
    expect(theme.scaffoldBackgroundColor.value, 0xFF0B0F13);
  });
}
