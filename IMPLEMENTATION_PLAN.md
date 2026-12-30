Implementation Plan for Hymn App UI/UX Refinement

1. DYNAMIC HYMN NUMBERING
   - Local hymns: keep numbers 1-49 (existing)
   - Remote hymns with DB hymn_number: use that number
   - Remote hymns without number: assign sequential starting at 50
   - Persist assignments in SharedPreferences via new RemoteHymnNumberStore
   - Files: remote_hymn_number_store.dart (new), hymn_repository.dart (modify)

2. PULL-TO-REFRESH
   - Add RefreshIndicator to LibraryView and SearchView ListViews
   - onRefresh triggers repository.loadAll() again
   - Error handling with error state display
   - Files: library_view.dart, library_view_model.dart, search_view.dart, search_view_model.dart

3. REMOVE RED IMAGE CONTAINER
   - Remove HymnBookArtwork() from LibraryView body Column
   - File: library_view.dart

4. REPLACE BRANDING ICON
   - In hymn_page.dart _BrandedRow, replace Icon(Icons.menu_book) with Image.asset('assets/fsflogo2.jpg')
   - File: hymn_page.dart

5. FSF LOGO ON HYMN READING SCREENS
   - Add Image.asset('assets/fsflogo.jpg') at bottom-centre of HymnDetailView
   - File: hymn_detail_view.dart

6. REDESIGN HYMN READING BACKGROUND
   - Improve HymnDetailView background, typography, spacing using admin dashboard tokens
   - File: hymn_detail_view.dart

7. NEW SPLASH SCREEN
   - Update flutter_native_splash config in pubspec.yaml: image = iconlogo.png, color = #000000
   - Run flutter pub run flutter_native_splash:create
   - File: pubspec.yaml

8. VERIFICATION
   - flutter analyze
   - flutter build apk --debug