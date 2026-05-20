import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/media_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/media_grid.dart';
import '../widgets/media_thumbnails.dart';
import '../widgets/grouped_media_list.dart';
import 'browser_screen.dart';
import 'settings_sheet.dart';
import 'date_filter_sheet.dart';
import 'preview_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaState = ref.watch(mediaProvider);
    final settings = ref.watch(settingsProvider);
    final filteredMedia = ref.watch(filteredMediaProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Galeria'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(mediaProvider.notifier).refresh(),
            tooltip: 'Odśwież',
          ),
          IconButton(
            icon: const Icon(Icons.folder_open_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BrowserScreen()),
              );
            },
            tooltip: 'Przeglądaj',
          ),
          IconButton(
            icon: const Icon(Icons.date_range_rounded),
            onPressed: () => _showDateFilter(context),
            tooltip: 'Filtruj daty',
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => _showSettingsSheet(context),
            tooltip: 'Ustawienia',
          ),
        ],
      ),
      body: _buildBody(mediaState, filteredMedia, settings),
    );
  }

  Widget _buildBody(
    MediaState mediaState,
    List<MediaItem> media,
    SettingsState settings,
  ) {
    if (mediaState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (mediaState.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64,
                color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(mediaState.error!,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => ref.read(mediaProvider.notifier).loadMedia(),
              icon: const Icon(Icons.refresh),
              label: const Text('Spróbuj ponownie'),
            ),
          ],
        ),
      );
    }

    if (media.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_library_outlined,
                size: 80,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text('Brak mediów',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Zrób zdjęcie lub dodaj pliki',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BrowserScreen()),
                );
              },
              icon: const Icon(Icons.folder_open_rounded),
              label: const Text('Przeglądaj pliki'),
            ),
          ],
        ),
      );
    }

    Widget listView;
    if (settings.viewMode == ViewMode.list) {
      listView = GroupedMediaList(
        media: media,
        allMedia: media,
        onTap: (item, index) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PreviewScreen(
                item: item,
                allMedia: media,
                initialIndex: index,
              ),
            ),
          );
        },
      );
    } else if (settings.viewMode == ViewMode.grid) {
      listView = MediaGrid(
        media: media,
        allMedia: media,
        onTap: (item, index) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PreviewScreen(
                item: item,
                allMedia: media,
                initialIndex: index,
              ),
            ),
          );
        },
      );
    } else {
      listView = MediaThumbnails(
        media: media,
        allMedia: media,
        onTap: (item, index) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PreviewScreen(
                item: item,
                allMedia: media,
                initialIndex: index,
              ),
            ),
          );
        },
      );
    }

    return Scrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      thickness: 6,
      radius: const Radius.circular(3),
      child: listView,
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const SettingsSheet(),
    );
  }

  void _showDateFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const DateFilterSheet(),
    );
  }
}
