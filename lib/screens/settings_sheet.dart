import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';

class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Ustawienia', style: Theme.of(context).textTheme.titleLarge),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                children: [
                  _SectionHeader(title: 'Widok'),
                  _ViewModeSelector(settings: settings, ref: ref),
                  const Divider(),
                  _SectionHeader(title: 'Sortowanie'),
                  _SortModeSelector(settings: settings, ref: ref),
                  const Divider(),
                  _SectionHeader(title: 'Filtry'),
                  SwitchListTile(
                    title: const Text('Pokaż zdjęcia'),
                    subtitle: const Text('Wyświetlaj obrazy w galerii'),
                    value: settings.showImages,
                    onChanged: (_) => ref.read(settingsProvider.notifier).toggleImages(),
                  ),
                  SwitchListTile(
                    title: const Text('Pokaż filmy'),
                    subtitle: const Text('Wyświetlaj wideo w galerii'),
                    value: settings.showVideos,
                    onChanged: (_) => ref.read(settingsProvider.notifier).toggleVideos(),
                  ),
                  const Divider(),
                  _SectionHeader(title: 'Motyw'),
                  ListTile(
                    title: const Text('Systemowy'),
                    leading: Icon(
                      Icons.brightness_auto_rounded,
                      color: settings.themeMode == ThemeMode.system
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    trailing: settings.themeMode == ThemeMode.system
                        ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                        : null,
                    onTap: () => ref.read(settingsProvider.notifier).setThemeMode(ThemeMode.system),
                  ),
                  ListTile(
                    title: const Text('Jasny'),
                    leading: Icon(
                      Icons.light_mode_rounded,
                      color: settings.themeMode == ThemeMode.light
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    trailing: settings.themeMode == ThemeMode.light
                        ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                        : null,
                    onTap: () => ref.read(settingsProvider.notifier).setThemeMode(ThemeMode.light),
                  ),
                  ListTile(
                    title: const Text('Ciemny'),
                    leading: Icon(
                      Icons.dark_mode_rounded,
                      color: settings.themeMode == ThemeMode.dark
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    trailing: settings.themeMode == ThemeMode.dark
                        ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                        : null,
                    onTap: () => ref.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ViewModeSelector extends StatelessWidget {
  final SettingsState settings;
  final WidgetRef ref;
  const _ViewModeSelector({required this.settings, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SegmentedButton<ViewMode>(
        segments: const [
          ButtonSegment(value: ViewMode.grid, icon: Icon(Icons.grid_view_rounded), label: Text('Kafelki')),
          ButtonSegment(value: ViewMode.list, icon: Icon(Icons.list_rounded), label: Text('Lista')),
          ButtonSegment(value: ViewMode.thumbnails, icon: Icon(Icons.photo_size_select_small_rounded), label: Text('Miniatury')),
        ],
        selected: {settings.viewMode},
        onSelectionChanged: (mode) {
          ref.read(settingsProvider.notifier).setViewMode(mode.first);
        },
      ),
    );
  }
}

class _SortModeSelector extends StatelessWidget {
  final SettingsState settings;
  final WidgetRef ref;
  const _SortModeSelector({required this.settings, required this.ref});

  @override
  Widget build(BuildContext context) {
    final sortOptions = [
      (SortMode.newestFirst, 'Najnowsze', Icons.arrow_downward_rounded),
      (SortMode.oldestFirst, 'Najstarsze', Icons.arrow_upward_rounded),
      (SortMode.sizeDesc, 'Rozmiar (malejąco)', Icons.storage_rounded),
      (SortMode.sizeAsc, 'Rozmiar (rosnąco)', Icons.storage_outlined),
      (SortMode.camera, 'Aparat', Icons.camera_alt_rounded),
      (SortMode.screenshots, 'Screenshots', Icons.screenshot_rounded),
    ];

    return Column(
      children: sortOptions.map((option) {
        final mode = option.$1;
        final label = option.$2;
        final icon = option.$3;
        final isSelected = settings.sortMode == mode;
        return ListTile(
          leading: Icon(icon, color: isSelected ? Theme.of(context).colorScheme.primary : null),
          title: Text(label),
          trailing: isSelected
              ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
              : null,
          onTap: () => ref.read(settingsProvider.notifier).setSortMode(mode),
        );
      }).toList(),
    );
  }
}
