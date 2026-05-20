import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/media_provider.dart';

void showMediaContextMenu(
  BuildContext context,
  Offset position,
  MediaItem item,
) {
  showMenu(
    context: context,
    position: RelativeRect.fromLTRB(
      position.dx,
      position.dy,
      position.dx,
      position.dy,
    ),
    items: <PopupMenuEntry<String>>[
      PopupMenuItem<String>(
        value: 'info',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.info_outline, size: 20),
            SizedBox(width: 12),
            Text('Informacje'),
          ],
        ),
        onTap: () => _showMediaInfo(context, item),
      ),
      PopupMenuItem<String>(
        value: 'share',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.share_rounded, size: 20),
            SizedBox(width: 12),
            Text('Udostępnij'),
          ],
        ),
        onTap: () => _shareMedia(item),
      ),
      const PopupMenuDivider(),
      PopupMenuItem<String>(
        value: 'delete',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.delete_outline, size: 20, color: Colors.red),
            SizedBox(width: 12),
            Text('Usuń', style: TextStyle(color: Colors.red)),
          ],
        ),
        onTap: () => _deleteMedia(context, item),
      ),
    ],
  );
}

void _showMediaInfo(BuildContext context, MediaItem item) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Informacje o pliku'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _InfoRow('Nazwa:', item.title),
            _InfoRow('ID:', item.id),
            _InfoRow(
              'Data:',
              item.dateTime?.toString().split('.').first ?? 'Nieznana',
            ),
            _InfoRow('Rozmiar:', _formatSize(item.fileSize)),
            _InfoRow('Typ:', item.isVideo ? 'Wideo' : 'Zdjęcie'),
            if (item.relativePath != null)
              _InfoRow('Ścieżka:', item.relativePath!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Zamknij'),
        ),
      ],
    ),
  );
}

void _shareMedia(MediaItem item) async {
  try {
    final file = await item.entity.file;
    if (file != null) {
      await Share.shareXFiles(
        [XFile(file.path)],
        text: item.title,
      );
    }
  } catch (e) {
    debugPrint('Błąd udostępniania: $e');
  }
}

void _deleteMedia(BuildContext context, MediaItem item) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Usuń plik?'),
      content: Text('Czy na pewno chcesz usunąć "${item.title}"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Anuluj'),
        ),
        TextButton(
          onPressed: () async {
            try {
              final file = await item.entity.file;
              if (file != null) {
                await file.delete();
              }
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Plik usunięty')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Błąd: $e')),
                );
              }
            }
          },
          child: const Text('Usuń', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

String _formatSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
