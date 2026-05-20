import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../providers/media_provider.dart';
import 'media_list.dart';

// Funkcja do grupowania po dacie, polskie locale
Map<String, List<MediaItem>> groupMediaByDay(List<MediaItem> items) {
  Intl.defaultLocale = 'pl';
  final DateFormat formatter = DateFormat('EEEE, d MMMM yyyy', 'pl');
  final Map<String, List<MediaItem>> grouped = {};
  for (final item in items) {
    final dt = item.dateTime ?? DateTime(2000);
    final key = formatter.format(dt);
    grouped.putIfAbsent(key, () => []).add(item);
  }
  return grouped;
}

/// ListView z nagłówkami dni (np. „środa, 29 maja 2024”) i mediami pod spodem
class GroupedMediaList extends StatelessWidget {
  final List<MediaItem> media;
  final List<MediaItem> allMedia;
  final void Function(MediaItem item, int index)? onTap;

  const GroupedMediaList({
    super.key,
    required this.media,
    required this.allMedia,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final grouped = groupMediaByDay(media);
    final dayKeys = grouped.keys.toList();
    int globalIndex = 0;

    return ListView.builder(
      itemCount: dayKeys.length,
      itemBuilder: (context, groupIdx) {
        final group = grouped[dayKeys[groupIdx]]!;
        final groupTitle = dayKeys[groupIdx];
        final startIdx = globalIndex;
        globalIndex += group.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                // z wielkiej litery
                groupTitle[0].toUpperCase() + groupTitle.substring(1),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ...group.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              return MediaListTile(
                item: item,
                onTap: () => onTap?.call(item, startIdx + idx),
              );
            }).toList(),
          ],
        );
      },
    );
  }
}
