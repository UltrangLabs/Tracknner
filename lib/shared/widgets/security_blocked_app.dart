import 'package:flutter/material.dart';

import '../constants/error_fallback_constants.dart';
import '../constants/shared_keys.dart';
import '../theme/app_theme.dart';
import 'app_error_fallback.dart';

/// App mínima que reemplaza a Tracknner cuando la protección detecta una
/// amenaza que bloquea (app modificada, root, hooks…). No ofrece reintentar.
class SecurityBlockedApp extends StatelessWidget {
  const SecurityBlockedApp({super.key = SharedKeys.securityBlocked});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme().theme(),
      home: Scaffold(
        body: AppErrorFallback(message: kSecurityBlockedStrings.message),
      ),
    );
  }
}
