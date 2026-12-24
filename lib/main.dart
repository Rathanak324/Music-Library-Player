import 'package:flutter/material.dart';
import 'package:flutter_project/ui/screens/main_screen.dart';

import 'ui/theme/app_theme.dart';

void main() {
  runApp(
    MaterialApp(
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: MainScreen(),
    ),
  );
}
