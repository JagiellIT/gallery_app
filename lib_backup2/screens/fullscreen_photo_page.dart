import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import '../utils/platform_helpers.dart';

class FullscreenPhotoPage extends StatefulWidget {
  final List<AssetEntity> mediaEntities;
  final int initialIndex;

  const FullscreenPhotoPage({super.key, required this.mediaEntities, required this.initialIndex});

  @override
  State<FullscreenPhotoPage> createState() => _FullscreenPhotoPageState();
}

class _FullscreenPhotoPageState extends State<FullscreenPhotoPage> {
  late PageController _pageController;
  late int _currentIndex;
  bool _isProcessing = false;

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

  AssetEntity get currentEntity => widget.mediaEntities[_currentIndex];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, elevation: 0, actions: [
        IconButton(icon: const Icon(Icons.folder_open), tooltip: 'Przejdź do folderu', onPressed: _openContainingFolder),
        IconButton(icon: const Icon(Icons.share), tooltip: 'Udostępnij', onPressed: _shareCurrent),
        IconButton(icon: const Icon(Icons.delete), tooltip: 'Usuń', onPressed: _deleteCurrent),
      ]),
      body: SafeArea(
        child: Stack(children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.mediaEntities.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (context, index) {
              final entity = widget.mediaEntities[index];
              final heroTag = entity.id;
              final provider = AssetEntityImageProvider(entity, isOriginal: true);
              return Center(
                child: Hero(
                  tag: heroTag,
                  child: PhotoView(
                    imageProvider: provider,
                    backgroundDecoration: const BoxDecoration(color: Colors.black),
                    minScale: PhotoViewComputedScale.contained,
                    maxScale: PhotoViewComputedScale.covered * 3.0,
                    enableRotation: true,
                  ),
                ),
              );
            },
          ),
          if (_isProcessing)
            const Positioned.fill(
              child: ColoredBox(color: Colors.black45, child: Center(child: CircularProgressIndicator())),
            ),
        ]),
      ),
    );
  }

  Future<void> _shareCurrent() async {
    setState(() => _isProcessing = true);
    try {
      final file = await currentEntity.file;
      if (file != null) {
        final xfile = XFile(file.path);
        await Share.shareXFiles([xfile]);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nie można uzyskać pliku do udostępnienia')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Błąd udostępniania: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _deleteCurrent() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Usuń'),
        content: const Text('Czy na pewno chcesz usunąć ten plik?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Anuluj')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Usuń')),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isProcessing = true);
    try {
      await PhotoManager.editor.deleteWithIds([currentEntity.id]);
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Błąd usuwania: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _openContainingFolder() async {
    setState(() => _isProcessing = true);
    try {
      final file = await currentEntity.file;
      if (file == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nie można uzyskać pliku')));
        return;
      }
      final dir = file.parent;
      final opened = await PlatformHelpers.openFolder(dir.path);
      if (!opened) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nie znaleziono aplikacji do otwarcia folderu')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Błąd otwierania folderu: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }
}
