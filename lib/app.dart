import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'data/auth_provider.dart';
import 'data/vocab_store.dart';
import 'services/api_service.dart';
import 'ui/auth/login_screen.dart';
import 'ui/auth/register_screen.dart';
import 'ui/buckets_tab.dart';
import 'ui/cards_tab.dart';
import 'ui/vocab_tab.dart';

class MainApp extends StatelessWidget {
  const MainApp({
    super.key,
    required this.authProvider,
    required this.apiService,
    required this.vocabStore,
  });

  final AuthProvider authProvider;
  final ApiService apiService;
  final VocabStore vocabStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Memcard',
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: AnimatedBuilder(
        animation: authProvider,
        builder: (context, _) {
          switch (authProvider.status) {
            case AuthStatus.unknown:
              return const _SplashScreen();
            case AuthStatus.unauthenticated:
              return _AuthGate(authProvider: authProvider);
            case AuthStatus.authenticated:
              return HomePage(
                authProvider: authProvider,
                apiService: apiService,
                vocabStore: vocabStore,
              );
          }
        },
      ),
    );
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    const seed = Color(0xFF5844CE); // vibrant purple
    final cs = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      // iOS-style smooth page transitions everywhere
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF0F0F1A)
          : const Color(0xFFF4F4FB),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? const Color(0xFF1C1C2E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: isDark
            ? const Color(0xFF0F0F1A)
            : const Color(0xFFF4F4FB),
        foregroundColor: isDark ? Colors.white : const Color(0xFF1A1A2E),
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: isDark ? Colors.white : const Color(0xFF1A1A2E),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF16162A) : Colors.white,
        indicatorColor: cs.primaryContainer,
        height: 68,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1C1C2E) : const Color(0xFFEEEEF8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: seed, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: seed,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Splash
// ---------------------------------------------------------------------------

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.style_rounded, size: 72, color: cs.primary),
            const SizedBox(height: 16),
            Text(
              'Memcard',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Auth gate — toggles between Login and Register
// ---------------------------------------------------------------------------

class _AuthGate extends StatefulWidget {
  const _AuthGate({required this.authProvider});
  final AuthProvider authProvider;

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _showLogin = true;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _showLogin
          ? LoginScreen(
              key: const ValueKey('login'),
              authProvider: widget.authProvider,
              onGoToRegister: () => setState(() => _showLogin = false),
            )
          : RegisterScreen(
              key: const ValueKey('register'),
              authProvider: widget.authProvider,
              onGoToLogin: () => setState(() => _showLogin = true),
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Main home (authenticated) — bottom NavigationBar
// ---------------------------------------------------------------------------

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.authProvider,
    required this.apiService,
    required this.vocabStore,
  });
  final AuthProvider authProvider;
  final ApiService apiService;
  final VocabStore vocabStore;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  Future<void> _deleteAccount() async {
    var deleting = false;
    String? error;
    final messenger = ScaffoldMessenger.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => PopScope(
          canPop: !deleting,
          child: AlertDialog(
            title: const Text('Delete account?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This permanently deletes your account, vocabulary, buckets, '
                  'and study progress, including saved flashcards on this device. '
                  'This cannot be undone.',
                ),
                if (deleting) ...[
                  const SizedBox(height: 20),
                  const Center(child: CircularProgressIndicator()),
                  const SizedBox(height: 12),
                  const Text('Deleting your account…'),
                ],
                if (error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: deleting
                    ? null
                    : () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: deleting
                    ? null
                    : () async {
                        setDialogState(() {
                          deleting = true;
                          error = null;
                        });
                        final deleted = await widget.authProvider
                            .deleteAccount();
                        if (!dialogContext.mounted) return;
                        if (deleted) {
                          Navigator.of(dialogContext).pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                widget.authProvider.errorMessage ??
                                    'Your account has been deleted.',
                              ),
                            ),
                          );
                        } else {
                          setDialogState(() {
                            deleting = false;
                            error =
                                widget.authProvider.errorMessage ??
                                'Unable to delete your account. Please try again.';
                          });
                        }
                      },
                child: const Text('Delete Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.style_outlined),
      selectedIcon: Icon(Icons.style),
      label: 'Cards',
    ),
    NavigationDestination(
      icon: Icon(Icons.translate_outlined),
      selectedIcon: Icon(Icons.translate),
      label: 'Vocab',
    ),
    NavigationDestination(
      icon: Icon(Icons.folder_outlined),
      selectedIcon: Icon(Icons.folder),
      label: 'Buckets',
    ),
  ];

  static const _titles = ['Cards', 'Vocabulary', 'Buckets'];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(_titles[_index]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PopupMenuButton<_AppMenuAction>(
              tooltip: 'Account',
              icon: CircleAvatar(
                radius: 18,
                backgroundColor: cs.primary.withValues(alpha: 0.15),
                child: Icon(Icons.person_outline, color: cs.primary, size: 20),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              onSelected: (action) {
                if (action == _AppMenuAction.logout) {
                  widget.authProvider.logout();
                } else if (action == _AppMenuAction.deleteAccount) {
                  _deleteAccount();
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _AppMenuAction.deleteAccount,
                  child: Row(
                    children: [
                      Icon(Icons.delete_forever_outlined, color: cs.error),
                      const SizedBox(width: 10),
                      Text('Delete Account', style: TextStyle(color: cs.error)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _AppMenuAction.logout,
                  child: Row(
                    children: [
                      Icon(Icons.logout),
                      const SizedBox(width: 10),
                      Text(
                        'Sign out',
                        style: TextStyle(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: IndexedStack(
            index: _index,
            children: [
              CardsTab(
                authProvider: widget.authProvider,
                apiService: widget.apiService,
              ),
              VocabTab(
                authProvider: widget.authProvider,
                apiService: widget.apiService,
                vocabStore: widget.vocabStore,
              ),
              BucketsTab(
                authProvider: widget.authProvider,
                apiService: widget.apiService,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(
            height: 0.5,
            thickness: 0.5,
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.1),
          ),
          NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) {
              FocusScope.of(context).unfocus();
              setState(() => _index = i);
            },
            destinations: _destinations,
          ),
        ],
      ),
    );
  }
}

enum _AppMenuAction { logout, deleteAccount }
