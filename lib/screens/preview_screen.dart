import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_player/video_player.dart';

import '../providers/media_provider.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  final MediaItem item;
  final List<MediaItem> allMedia;
  final int initialIndex;

  const PreviewScreen({
    super.key,
    required this.item,
    required this.allMedia,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  late PageController _pageController;
  int _currentIndex = 0;
  double _rotationAngle = 0.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.allMedia.indexOf(widget.item);
    if (_currentIndex < 0) _currentIndex = 0;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _rotate() {
    setState(() {
      _rotationAngle = (_rotationAngle + 90) % 360;
    });
  }

  Future<void> _deleteCurrent() async {
    final item = widget.allMedia[_currentIndex];
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Usuń'),
        content: Text('Usunąć "${item.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Usuń'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await PhotoManager.editor.deleteWithIds([item.entity.id]);
      ref.read(mediaProvider.notifier).refresh();
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        title: Text(
          widget.allMedia[_currentIndex].title,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.rotate_90_degrees_ccw_rounded),
            tooltip: 'Obróć o 90°',
            onPressed: _rotate,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Usuń',
            onPressed: _deleteCurrent,
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.allMedia.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
            _rotationAngle = 0.0;
          });
        },
        itemBuilder: (context, index) {
          final item = widget.allMedia[index];
          if (item.isVideo) {
            return _VideoViewer(item: item);
          }
          return _ImageViewer(
            item: item,
            rotationAngle: _rotationAngle,
          );
        },
      ),
      bottomNavigationBar: Container(
        color: Colors.black87,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${_currentIndex + 1} / ${widget.allMedia.length}',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageViewer extends StatelessWidget {
  final MediaItem item;
  final double rotationAngle;
  const _ImageViewer({required this.item, required this.rotationAngle});

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 5.0,
      child: FutureBuilder<Widget>(
        future: _buildImage(),
        builder: (context, snapshot) {
          if (snapshot.hasData) return snapshot.data!;
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Future<Widget> _buildImage() async {
    try {
      final originBytes = await item.entity.originBytes;
      if (originBytes != null && originBytes.isNotEmpty) {
        return Transform.rotate(
          angle: rotationAngle * (3.14159 / 180),
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 5.0,
            child: Image.memory(
              originBytes,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => _fallbackImage(),
            ),
          ),
        );
      }
    } catch (_) {}
    return _fallbackImage();
  }

  Widget _fallbackImage() {
    return FutureBuilder<Uint8List?>(
      future: item.entity.thumbnailDataWithSize(
        const ThumbnailSize(2048, 2048),
      ),
      builder: (_, snap) {
        if (snap.hasData && snap.data != null && snap.data!.isNotEmpty) {
          return Transform.rotate(
            angle: rotationAngle * (3.14159 / 180),
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 5.0,
              child: Image.memory(snap.data!, fit: BoxFit.contain),
            ),
          );
        }
        return const Center(
          child: Text('Nie można załadować',
              style: TextStyle(color: Colors.white54)),
        );
      },
    );
  }
}

class _VideoViewer extends StatefulWidget {
  final MediaItem item;
  const _VideoViewer({required this.item});

  @override
  State<_VideoViewer> createState() => _VideoViewerState();
}

class _VideoViewerState extends State<_VideoViewer> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      final file = await widget.item.entity.file;
      if (file != null && mounted) {
        _controller = VideoPlayerController.file(file);
        await _controller!.initialize();
        _controller!.play();
        if (mounted) setState(() => _initialized = true);
      }
    } catch (_) {
      if (mounted) setState(() => _initialized = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: _controller!.value.aspectRatio,
            child: VideoPlayer(_controller!),
          ),
        ),
        GestureDetector(
          onTap: () {
            if (_controller!.value.isPlaying) {
              _controller!.pause();
            } else {
              _controller!.play();
            }
            setState(() {});
          },
          child: Container(
            color: Colors.transparent,
            child: Center(
              child: AnimatedOpacity(
                opacity: _controller!.value.isPlaying ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: const Icon(
                  Icons.play_circle_fill_rounded,
                  color: Colors.white70,
                  size: 72,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _controller!.value.isInitialized
              ? VideoProgressIndicator(
                  _controller!,
                  allowScrubbing: true,
                  colors: VideoProgressColors(
                    playedColor: Theme.of(context).colorScheme.primary,
                    bufferedColor: Colors.white24,
                    backgroundColor: Colors.white12,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
