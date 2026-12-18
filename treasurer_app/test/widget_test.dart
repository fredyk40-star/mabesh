import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gmpc_treasurer/core/theme/gmpc_theme.dart';

void main() {
  testWidgets('GMPC theme uses the brand colours', (WidgetTester tester) async {
    final theme = gmpcTheme();

    expect(theme.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
    expect(theme.colorScheme.primary, const Color(0xFF0B4DBB));
    expect(theme.colorScheme.secondary, const Color(0xFF1E88E5));
  });
}
