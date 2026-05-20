import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/media_provider.dart';

class FullscreenViewer extends ConsumerStatefulWidget {
  final List<MediaItem> media;
  final int initialIndex;

  const FullscreenViewer({
    super.key,
    required this.media,
    required this.initialIndex,
  });

  @override
  ConsumerState<FullscreenViewer> createState() => _FullscreenViewerState();
}

class _FullscreenViewerState extends ConsumerState<FullscreenViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.media[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        title: Text(
          '${_currentIndex + 1} / ${widget.media.length}',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Udostępnij',
            onPressed: () => _share(item),
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded),
            tooltip: 'Usuń',
            onPressed: () => _delete(item),
          ),
          IconButton(
            icon: const Icon(Icons.folder_open_rounded),
            tooltip: 'Przejdź do pliku',
            onPressed: () => _openFileManager(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.share_rounded),
        onPressed: () => _share(widget.media[_currentIndex]),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.media.length,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
        },
        itemBuilder: (context, index) {
          final mediaItem = widget.media[index];
          return _MediaPage(item: mediaItem);
        },
      ),
    );
  }

  Future<void> _share(MediaItem item) async {
    final file = await ref.read(mediaProvider.notifier).getFile(item);
    if (file == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nie można udostępnić')),
        );
      }
      return;
    }
    try {
      await Share.shareXFiles([XFile(file.path)], text: item.title);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd: $e')),
        );
      }
    }
  }

  Future<void> _delete(MediaItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Usuń plik'),
        content: Text('Usunąć "${item.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Anuluj'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Usuń'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success =
          await ref.read(mediaProvider.notifier).deleteMedia(item);
      if (success && mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _openFileManager() async {
    try {
      await Process.run('xdg-open', ['/'], runInShell: true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Otwórz menedżer plików ręcznie'),
          ),
        );
      }
    }
  }
}

class _MediaPage extends StatefulWidget {
  final MediaItem item;
  const _MediaPage({required this.item});

  @override
  State<_MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<_MediaPage> {
  Future<File?>? _fileFuture;

  @override
  void initState() {
    super.initState();
    _fileFuture = widget.item.entity.file;
  }

  @override
  void didUpdateWidget(covariant _MediaPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _fileFuture = widget.item.entity.file;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.item.isVideo) {
      return FutureBuilder<File?>(
        future: _fileFuture,
        builder: (context, snapshot) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.play_circle_outline,
                    color: Colors.white54, size: 80),
                const SizedBox(height: 16),
                Text(
                  widget.item.title,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                if (snapshot.hasData)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '📁 ${snapshot.data!.path}',
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          );
        },
      );
    }

    return FutureBuilder<File?>(
      future: _fileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final file = snapshot.data;
        if (file == null) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image, color: Colors.white38, size: 64),
                SizedBox(height: 8),
                Text('Nie można wczytać obrazu',
                    style: TextStyle(color: Colors.white54)),
              ],
            ),
          );
        }

        return PhotoView(
          imageProvider: FileImage(file),
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 3,
          backgroundDecoration:
              const BoxDecoration(color: Colors.black),
          loadingBuilder: (context, event) => const Center(
            child: CircularProgressIndicator(),
          ),
          errorBuilder: (context, error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.broken_image,
                    color: Colors.white38, size: 64),
                const SizedBox(height: 8),
                Text('Błąd: $error',
                    style: const TextStyle(color: Colors.white54)),
              ],
            ),
          ),
        );
      },
    );
  }
}
