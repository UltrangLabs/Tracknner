import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_error_fallback.dart';

/// App mínima que se muestra si la app no pudo arrancar (p. ej. la base no
/// abrió). Ofrece reintentar el arranque.
class StartupErrorApp extends StatelessWidget {
  final VoidCallback onRetry;

  const StartupErrorApp({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme().theme(),
      home: Scaffold(body: AppErrorFallback(onRetry: onRetry)),
    );
  }
}
