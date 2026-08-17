import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/home_screen.dart';
import 'services/random_org_service.dart';
import 'theme/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const ProviderScope(child: OraculoCiganoApp()));
}

class OraculoCiganoApp extends StatelessWidget {
  const OraculoCiganoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: Brightness.dark,
    );

    return MaterialApp(
      title: 'Oráculo Cigano',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: AppColors.scaffoldBackground,
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.surfaceRaised,
          contentTextStyle: const TextStyle(color: AppColors.textPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      home: const _FallbackWatcher(child: HomeScreen()),
    );
  }
}

/// Surfaces a fallback the moment it happens, anywhere in the app.
///
/// The reading screen states provenance on its own, but a fallback during a
/// draw the user has already navigated away from would otherwise pass silently.
class _FallbackWatcher extends ConsumerStatefulWidget {
  const _FallbackWatcher({required this.child});

  final Widget child;

  @override
  ConsumerState<_FallbackWatcher> createState() => _FallbackWatcherState();
}

class _FallbackWatcherState extends ConsumerState<_FallbackWatcher> {
  late final StreamSubscription<RandomOrgFallbackEvent> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = ref
        .read(randomOrgServiceProvider)
        .fallbackEvents
        .listen((_) {
          if (!mounted) return;
          final messenger = ScaffoldMessenger.maybeOf(context);
          messenger?.showSnackBar(
            const SnackBar(
              content: Text(
                'RANDOM.ORG indisponível — o baralho foi embaralhado neste '
                'aparelho.',
              ),
            ),
          );
        });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
