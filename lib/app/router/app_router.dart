import 'dart:async';

import 'package:flutter/material.dart';

import '../app_shell.dart';
import '../../features/app_navigation_bar/app_navigation_bar_module.dart';
import '../di/app_dependencies.dart';
import '../../core/domain/entities/app_user.dart';
import '../../core/domain/entities/saved_bible_verse.dart';

class AppRouter {
  AppRouter(this._dependencies);

  final AppDependencies _dependencies;
  AppUser? _currentUser;
  final ValueNotifier<String?> _profilePhotoPath = ValueNotifier(null);

  static const String splashRoute = '/';
  static const String loginRoute = '/login';
  static const String homeRoute = '/home';
  static const String bibleRoute = '/bible';
  static const String harpaRoute = '/harpa';
  static const String libraryRoute = '/library';
  static const String searchRoute = '/search';
  static const String savedHymnsRoute = '/library/saved-hymns';
  static const String savedVersesRoute = '/library/saved-verses';

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splashRoute:
        return MaterialPageRoute<void>(
          builder: (_) => _dependencies.splashModule.buildSplashPage(
            onCompleted: (context) => unawaited(_restoreSession(context)),
          ),
          settings: settings,
        );
      case homeRoute:
        return _buildMainRoute(
          settings,
          AppNavigationDestination.home,
          (context) => _dependencies.homeModule.buildHomePage(
            userName: _currentUser?.fullName ?? 'Visitante',
            onOpenBible: () {
              Navigator.of(context).pushReplacementNamed(bibleRoute);
            },
            onOpenHymns: () {
              Navigator.of(context).pushReplacementNamed(harpaRoute);
            },
          ),
        );
      case bibleRoute:
        return _buildMainRoute(settings, AppNavigationDestination.bible, (_) {
          final argument = settings.arguments;
          final savedVerse = argument is SavedBibleVerse ? argument : null;
          return _dependencies.bibleModule.buildBiblePage(
            initialReference:
                savedVerse?.chapterReference ??
                (argument is String ? argument : null),
            initialVerseNumber: savedVerse?.verse,
          );
        });
      case harpaRoute:
        return _buildMainRoute(
          settings,
          AppNavigationDestination.harpa,
          (_) => _dependencies.harpaModule.buildHarpaPage(
            initialHymnNumber: settings.arguments is int
                ? settings.arguments as int
                : null,
          ),
        );
      case libraryRoute:
        return _buildMainRoute(
          settings,
          AppNavigationDestination.library,
          (context) => _dependencies.libraryModule.buildLibraryPage(
            onOpenSavedHymns: () async {
              await Navigator.of(context).pushNamed<void>(savedHymnsRoute);
            },
            onOpenSavedVerses: () async {
              await Navigator.of(context).pushNamed<void>(savedVersesRoute);
            },
            profilePhotoPath: _profilePhotoPath,
            onProfilePhotoSelected: (sourcePath) async {
              final photoPath = await _dependencies.authenticationModule
                  .saveProfilePhoto(sourcePath);
              final user = _currentUser;
              if (user != null) {
                _currentUser = AppUser(
                  fullName: user.fullName,
                  profilePhotoPath: photoPath,
                );
              }
              _profilePhotoPath.value = photoPath;
            },
            onSignOut: () async {
              try {
                await _dependencies.libraryModule.clearSavedItems();
                await _dependencies.authenticationModule.signOut();
                _currentUser = null;
                _profilePhotoPath.value = null;
                if (!context.mounted) return;
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil(loginRoute, (route) => false);
              } catch (_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Não foi possível encerrar a sessão. Tente novamente.',
                      ),
                    ),
                  );
              }
            },
          ),
        );
      case savedHymnsRoute:
        return _buildMainRoute(
          settings,
          AppNavigationDestination.library,
          (context) => _dependencies.libraryModule.buildSavedHymnsPage(
            onOpenHymn: (hymn) {
              Navigator.of(
                context,
              ).pushNamed<void>(harpaRoute, arguments: hymn.number);
            },
          ),
        );
      case savedVersesRoute:
        return _buildMainRoute(
          settings,
          AppNavigationDestination.library,
          (context) => _dependencies.libraryModule.buildSavedVersesPage(
            onOpenVerse: (verse) {
              Navigator.of(
                context,
              ).pushNamed<void>(bibleRoute, arguments: verse);
            },
          ),
        );
      case searchRoute:
        return MaterialPageRoute<void>(
          builder: (context) => _dependencies.searchModule.buildSearchPage(
            onOpenBibleReference: (reference) {
              Navigator.of(
                context,
              ).pushNamed<void>(bibleRoute, arguments: reference);
            },
            onOpenHymn: (number) {
              Navigator.of(
                context,
              ).pushNamed<void>(harpaRoute, arguments: number);
            },
          ),
          settings: settings,
        );
      case loginRoute:
      default:
        _currentUser = null;
        return MaterialPageRoute<void>(
          builder: (_) => _dependencies.authenticationModule.buildLoginPage(
            onAuthenticated: (userName) {
              _currentUser = AppUser(fullName: userName);
              _profilePhotoPath.value = null;
            },
          ),
          settings: settings,
        );
    }
  }

  Route<void> _buildMainRoute(
    RouteSettings settings,
    AppNavigationDestination currentDestination,
    Widget Function(BuildContext context) pageBuilder,
  ) {
    return MaterialPageRoute<void>(
      builder: (context) => AppShell(
        body: pageBuilder(context),
        bottomNavigationBar: _buildBottomNavigationBar(
          context,
          currentDestination,
        ),
        profilePhotoPath: _profilePhotoPath,
        onSearch: () {
          Navigator.of(context).pushNamed<void>(searchRoute);
        },
        showSaveAction:
            currentDestination == AppNavigationDestination.bible ||
            currentDestination == AppNavigationDestination.harpa,
        onSave: () => _savePendingItems(context),
      ),
      settings: settings,
    );
  }

  Future<void> _restoreSession(BuildContext context) async {
    try {
      final user = await _dependencies.authenticationModule.restoreSession();
      if (!context.mounted) return;
      _currentUser = user;
      _profilePhotoPath.value = user?.profilePhotoPath;
      Navigator.of(
        context,
      ).pushReplacementNamed(user == null ? loginRoute : homeRoute);
    } catch (_) {
      if (!context.mounted) return;
      _currentUser = null;
      _profilePhotoPath.value = null;
      Navigator.of(context).pushReplacementNamed(loginRoute);
    }
  }

  Future<bool> _savePendingItems(BuildContext context) async {
    try {
      final count = await _dependencies.libraryModule.savePendingSelection();
      if (!context.mounted) return false;

      final message = count == 0
          ? 'Nenhum item novo para salvar.'
          : count == 1
          ? 'Item salvo na biblioteca.'
          : '$count itens salvos na biblioteca.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return count > 0;
    } catch (_) {
      if (!context.mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o item.')),
      );
      return false;
    }
  }

  Widget _buildBottomNavigationBar(
    BuildContext context,
    AppNavigationDestination currentDestination,
  ) {
    return _dependencies.appNavigationBarModule.buildNavigationBar(
      currentDestination: currentDestination,
      onDestinationSelected: (destination) {
        if (destination == currentDestination) {
          return;
        }

        Navigator.of(
          context,
        ).pushReplacementNamed(_routeForDestination(destination));
      },
    );
  }

  String _routeForDestination(AppNavigationDestination destination) {
    switch (destination) {
      case AppNavigationDestination.home:
        return homeRoute;
      case AppNavigationDestination.bible:
        return bibleRoute;
      case AppNavigationDestination.harpa:
        return harpaRoute;
      case AppNavigationDestination.library:
        return libraryRoute;
    }
  }
}
