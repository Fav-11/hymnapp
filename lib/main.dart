import 'dart:async';
import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/entitlement_repository.dart';
import 'data/repositories/hymn_repository.dart';
import 'data/repositories/offline_hymns_store.dart';
import 'data/repositories/saved_hymns_repository.dart';
import 'data/services/update_service.dart';
import 'ui/features/library/library_view.dart';
import 'ui/features/library/library_view_model.dart';
import 'ui/features/offline/offline_access_view_model.dart';
import 'ui/features/saved/saved_view.dart';
import 'ui/features/saved/saved_view_model.dart';
import 'ui/features/search/search_view.dart';
import 'ui/features/search/search_view_model.dart';
import 'ui/features/paywall/paywall_view.dart';
import 'ui/features/settings/settings_view.dart';
import 'ui/features/topics/topics_view.dart';
import 'ui/core/fsf_background.dart';
import 'ui/core/update_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://vcqrzjucroamwkwtqeqi.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZjcXJ6anVjcm9hbXdrd3RxZXFpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE3MTY5OTUsImV4cCI6MjA2NzI5Mjk5NX0.7fD_nuT7QgTkYP7vHskKvk8QIpQEd2QMzHgYCJLNu5s',
  );

  runApp(const FsfHymnApp());
}

class FsfHymnApp extends StatelessWidget {
  const FsfHymnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'fsfhymn',
      theme: buildFsfTheme(),
      debugShowCheckedModeBanner: false,
      // Wrap every screen in the app-wide gradient background.
      builder: (context, child) =>
          FsfBackground(child: child ?? const SizedBox.shrink()),
      home: const HomeShell(),
    );
  }
}

/// App shell with the five-tab bottom navigation:
/// Library, Search, Saved, Categories, Settings.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  bool _showSplash = true;

  final HymnRepository _hymnRepository = HymnRepository();
  final SavedHymnsRepository _savedRepository = SavedHymnsRepository();
  final EntitlementRepository _entitlementRepository = EntitlementRepository();
  late final OfflineAccessViewModel _offlineViewModel = OfflineAccessViewModel(
    store: OfflineHymnsStore(),
    entitlements: _entitlementRepository,
  );

  late final LibraryViewModel _libraryViewModel =
      LibraryViewModel(repository: _hymnRepository)..load();
  late final SearchViewModel _searchViewModel =
      SearchViewModel(repository: _hymnRepository);
  late final SavedViewModel _savedViewModel =
      SavedViewModel(repository: _savedRepository)..load();

  int _currentIndex = 0;
  late final PageController _pageController = PageController();

  late final Future<void> _ready;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Load the offline library and the entitlement cache, then re-check with
    // the server when a session exists (self-heals delayed webhooks). The
    // paywall only opens after this finishes, so paid users never briefly
    // see it while the loads are still in flight.
    _ready = _loadReady();
    // Show the splash, then the tabs. If the user has not paid for offline
    // access, open the paywall sheet so they can pay. Tapping outside closes it.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      await _ready;
      if (!mounted) return;
      // Mandatory update check before showing the app.
      final update = await _checkForUpdate();
      if (!mounted) return;
      if (update.available) {
        setState(() => _showSplash = false);
        await showUpdateDialog(
          context: context,
          update: update,
          onUpdateComplete: () async {
            // Reload the app after update completes.
            if (!mounted) return;
            setState(() => _showSplash = true);
          },
        );
        return;
      }
      setState(() => _showSplash = false);
      if (!_offlineViewModel.isPaid) {
        showPaywallSheet(context, offline: _offlineViewModel);
      }
    });
  }

  Future<UpdateInfo> _checkForUpdate() async {
    try {
      final service = UpdateService(
        versionUrl: 'https://fsf-hymn-payments.jtechcloud.workers.dev/version',
      );
      final result = await service.checkForUpdate();
      service.dispose();
      return result;
    } catch (_) {
      return const UpdateInfo(
        available: false,
        version: '',
        buildNumber: 0,
        url: '',
        notes: '',
      );
    }
  }

  Future<void> _loadReady() async {
    await _offlineViewModel.load();
    await _entitlementRepository.load();
    if (_entitlementRepository.isSignedIn) {
      await _entitlementRepository.refreshFromServer();
    }
  }

  // Re-check the entitlement when the app returns to the foreground, for
  // example right after the Paystack payment page in the browser.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _entitlementRepository.isSignedIn) {
      _entitlementRepository.refreshFromServer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: 'Hymns',
    ),
    NavigationDestination(
      icon: Icon(Icons.search),
      selectedIcon: Icon(Icons.search),
      label: 'Search',
    ),
    NavigationDestination(
      icon: Icon(Icons.bookmark_border),
      selectedIcon: Icon(Icons.bookmark),
      label: 'Saved',
    ),
    NavigationDestination(
      icon: Icon(Icons.grid_view_outlined),
      selectedIcon: Icon(Icons.grid_view),
      label: 'Categories',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Image.asset(
            'assets/fsflogo.jpg',
            width: 140,
            height: 140,
            fit: BoxFit.contain,
          ),
        ),
      );
    }
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        physics: const BouncingScrollPhysics(),
        children: [
          LibraryView(
            viewModel: _libraryViewModel,
            savedViewModel: _savedViewModel,
            offlineViewModel: _offlineViewModel,
            onGoSearch: () {
              _pageController.jumpToPage(1);
            },
          ),
          SearchView(
            viewModel: _searchViewModel,
            savedViewModel: _savedViewModel,
            offlineViewModel: _offlineViewModel,
          ),
          SavedView(
            viewModel: _savedViewModel,
            hymnRepository: _hymnRepository,
            offlineViewModel: _offlineViewModel,
          ),
          TopicsView(
            onBrowseHymns: () => _pageController.jumpToPage(0),
          ),
          SettingsView(
            entitlements: _entitlementRepository,
            offline: _offlineViewModel,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          _pageController.jumpToPage(index);
          setState(() => _currentIndex = index);
        },
        destinations: _destinations,
      ),
    );
  }
}
