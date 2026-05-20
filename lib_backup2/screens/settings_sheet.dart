import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import 'package:intl/intl.dart';

class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  DateTimeRange _presetRange(String key) {
    final now = DateTime.now();
    switch (key) {
      case 'today':
        return DateTimeRange(start: DateTime(now.year, now.month, now.day), end: DateTime(now.year, now.month, now.day));
      case 'week':
        final start = now.subtract(Duration(days: now.weekday - 1));
        return DateTimeRange(start: DateTime(start.year, start.month, start.day), end: DateTime(now.year, now.month, now.day));
      case 'month':
        final start = DateTime(now.year, now.month, 1);
        return DateTimeRange(start: start, end: DateTime(now.year, now.month, now.day));
      case 'year':
        final start = DateTime(now.year, 1, 1);
        return DateTimeRange(start: start, end: DateTime(now.year, now.month, now.day));
      default:
        return DateTimeRange(start: now, end: now);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final df = DateFormat('d MMMM yyyy', 'pl');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.view_module),
              title: const Text('Widok siatka'),
              trailing: Radio(
                value: ViewMode.grid,
                groupValue: settings.viewMode,
                onChanged: (ViewMode? v) => ref.read(settingsProvider.notifier).setViewMode(ViewMode.grid),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.view_list),
              title: const Text('Widok lista'),
              trailing: Radio(
                value: ViewMode.list,
                groupValue: settings.viewMode,
                onChanged: (ViewMode? v) => ref.read(settingsProvider.notifier).setViewMode(ViewMode.list),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_size_select_small),
              title: const Text('Widok miniatur'),
              trailing: Radio(
                value: ViewMode.thumbnails,
                groupValue: settings.viewMode,
                onChanged: (ViewMode? v) => ref.read(settingsProvider.notifier).setViewMode(ViewMode.thumbnails),
              ),
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Przyspieszone przewijanie'),
              subtitle: const Text('Szybsze przewijanie w widokach listy i siatki'),
              value: settings.fastScroll,
              onChanged: (v) => ref.read(settingsProvider.notifier).setFastScroll(v),
              secondary: const Icon(Icons.speed),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Presety zakresów dat', style: Theme.of(context).textTheme.titleSmall),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () {
                    final r = _presetRange('today');
                    ref.read(settingsProvider.notifier).setDateRange(r);
                    Navigator.pop(context);
                  },
                  child: const Text('Dzisiaj'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final r = _presetRange('week');
                    ref.read(settingsProvider.notifier).setDateRange(r);
                    Navigator.pop(context);
                  },
                  child: const Text('Ostatni tydzień'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final r = _presetRange('month');
                    ref.read(settingsProvider.notifier).setDateRange(r);
                    Navigator.pop(context);
                  },
                  child: const Text('Ostatni miesiąc'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final r = _presetRange('year');
                    ref.read(settingsProvider.notifier).setDateRange(r);
                    Navigator.pop(context);
                  },
                  child: const Text('Ten rok'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(settingsProvider.notifier).clearDateRange();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.clear),
              label: const Text('Wyczyść filtr dat'),
            ),
            const SizedBox(height: 12),
            const Divider(),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Motyw aplikacji', style: Theme.of(context).textTheme.titleSmall),
            ),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<ThemeMode>(
                    title: const Text('Systemowy'),
                    value: ThemeMode.system,
                    groupValue: settings.themeMode,
                    onChanged: (m) => ref.read(settingsProvider.notifier).setThemeMode(m ?? ThemeMode.system),
                  ),
                ),
                Expanded(
                  child: RadioListTile<ThemeMode>(
                    title: const Text('Jasny'),
                    value: ThemeMode.light,
                    groupValue: settings.themeMode,
                    onChanged: (m) => ref.read(settingsProvider.notifier).setThemeMode(m ?? ThemeMode.system),
                  ),
                ),
                Expanded(
                  child: RadioListTile<ThemeMode>(
                    title: const Text('Ciemny'),
                    value: ThemeMode.dark,
                    groupValue: settings.themeMode,
                    onChanged: (m) => ref.read(settingsProvider.notifier).setThemeMode(m ?? ThemeMode.system),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (settings.dateRange != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Aktualny filtr: ${df.format(settings.dateRange!.start)} — ${df.format(settings.dateRange!.end)}'),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
