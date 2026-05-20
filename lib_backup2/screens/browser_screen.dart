import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key});

  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen> {
  List<FileSystemEntity> _files = [];
  String _currentPath = '/storage/emulated/0';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDirectory(_currentPath);
  }

  Future<void> _loadDirectory(String path) async {
    setState(() => _isLoading = true);
    try {
      final dir = Directory(path);
      final entities = await dir.list().toList();
      entities.sort((a, b) {
        // Katalogi pierwsze
        if (a is Directory && b is! Directory) return -1;
        if (a is! Directory && b is Directory) return 1;
        return a.path.compareTo(b.path);
      });
      setState(() {
        _files = entities;
        _currentPath = path;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd: $e')),
        );
      }
    }
  }

  Future<void> _pickDirectory() async {
    final result = await FilePicker.platform.getDirectoryPath();
    if (result != null) {
      _loadDirectory(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentPath.split('/').last.isEmpty
              ? 'Przeglądaj'
              : _currentPath.split('/').last,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open_rounded),
            onPressed: _pickDirectory,
            tooltip: 'Wybierz folder',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Ścieżka
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  child: Text(
                    _currentPath,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Lista plików
                Expanded(
                  child: _files.isEmpty
                      ? Center(
                          child: Text(
                            'Pusty folder',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _files.length,
                          itemBuilder: (context, index) {
                            final entity = _files[index];
                            final isDir = entity is Directory;
                            final name = entity.path.split('/').last;
                            final isImage = name.endsWith('.jpg') ||
                                name.endsWith('.jpeg') ||
                                name.endsWith('.png') ||
                                name.endsWith('.gif') ||
                                name.endsWith('.webp');
                            final isVideo = name.endsWith('.mp4') ||
                                name.endsWith('.mov') ||
                                name.endsWith('.avi') ||
                                name.endsWith('.mkv');

                            IconData icon;
                            if (isDir) {
                              icon = Icons.folder_rounded;
                            } else if (isImage) {
                              icon = Icons.image_rounded;
                            } else if (isVideo) {
                              icon = Icons.videocam_rounded;
                            } else {
                              icon = Icons.insert_drive_file_rounded;
                            }

                            return ListTile(
                              leading: Icon(
                                icon,
                                color: isDir
                                    ? Theme.of(context)
                                        .colorScheme
                                        .primary
                                    : null,
                              ),
                              title: Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: isDir
                                  ? Icon(Icons.chevron_right)
                                  : null,
                              onTap: () {
                                if (isDir) {
                                  _loadDirectory(entity.path);
                                } else if (isImage || isVideo) {
                                  _openFile(entity.path);
                                }
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  void _openFile(String path) {
    // TODO: otworzyć podgląd zdjęcia/wideo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Otwieranie: $path')),
    );
  }
}
