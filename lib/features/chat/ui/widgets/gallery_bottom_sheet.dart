import 'dart:io';
import 'dart:typed_data';

import 'package:chatapp_flutter/features/chat/ui/widgets/image_preview_overlay.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:photo_manager/photo_manager.dart';

class GalleryBottomSheet extends StatefulWidget {
  final Function(List<File>) onSend;
  final VoidCallback? onBrowse;

  const GalleryBottomSheet({super.key, required this.onSend, this.onBrowse});

  @override
  State<GalleryBottomSheet> createState() => _GalleryBottomSheetState();
}

class _GalleryBottomSheetState extends State<GalleryBottomSheet> {
  List<AssetEntity> _assets = [];
  final List<AssetEntity> _selectedAssets = [];
  bool _isLoading = true;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _fetchAssets();
  }

  Future<void> _fetchAssets() async {
    final PermissionState ps = await PhotoManager.requestPermissionExtend();
    if (ps.isAuth) {
      setState(() {
        _hasPermission = true;
      });

      // Get albums
      final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList(
        type: RequestType.image,
      );

      if (paths.isNotEmpty) {
        // Get recent photos from the first album (usually "Recent")
        final List<AssetEntity> entities = await paths[0].getAssetListPaged(
          page: 0,
          size: 100, // Load first 100 photos
        );

        setState(() {
          _assets = entities;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _hasPermission = false;
        _isLoading = false;
      });
    }
  }

  void _toggleSelection(AssetEntity asset) {
    setState(() {
      if (_selectedAssets.contains(asset)) {
        _selectedAssets.remove(asset);
      } else {
        _selectedAssets.add(asset);
      }
    });
  }

  Future<void> _handleSend() async {
    if (_selectedAssets.isEmpty) return;

    final List<File> files = [];
    for (final asset in _selectedAssets) {
      final file = await asset.file;
      if (file != null) {
        files.add(file);
      }
    }
    widget.onSend(files);
    Navigator.pop(context);
  }

  void _handleLongPress(AssetEntity asset) {
    showDialog(
      context: context,
      builder: (context) => ImagePreviewOverlay(
        asset: asset,
        onSend: (file) {
          widget.onSend([file]);
          Navigator.pop(context);
          Navigator.pop(context);
        },
        onEditComplete: (file) {
          widget.onSend([file]);
          Navigator.pop(context);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasPermission) {
      return Container(
        height: 300,
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Permission denied"),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: _fetchAssets,
                    child: const Text("Retry"),
                  ),
                  TextButton(
                    onPressed: () => PhotoManager.openSetting(),
                    child: const Text("Open Settings"),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title & Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Photos",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    if (widget.onBrowse != null) ...[
                      Container(
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TextButton.icon(
                          onPressed: widget.onBrowse,
                          icon: const Icon(
                            Icons.folder_open,
                            size: 16,
                            color: Colors.black87,
                          ),
                          label: const Text(
                            "Browse",
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                    ],
                    if (_selectedAssets.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedAssets.clear();
                          });
                        },
                        child: const Text("Clear"),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Grid
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _assets.isEmpty
                ? const Center(child: Text("No photos found"))
                : GridView.builder(
                    padding: const EdgeInsets.all(2),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 2,
                          mainAxisSpacing: 2,
                        ),
                    itemCount: _assets.length,
                    itemBuilder: (context, index) {
                      final asset = _assets[index];
                      final isSelected = _selectedAssets.contains(asset);

                      return GestureDetector(
                        onTap: () => _toggleSelection(asset),
                        onLongPress: () => _handleLongPress(asset),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AssetEntityImage(
                              asset,
                              isOriginal: false,
                              thumbnailSize: const ThumbnailSize.square(200),
                              fit: BoxFit.cover,
                            ),
                            if (isSelected)
                              Container(
                                color: Colors.black.withOpacity(0.3),
                                child: const Center(
                                  child: Icon(
                                    Ionicons.checkmark_circle,
                                    color: Colors.blue,
                                    size: 30,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // Floating Send Button
          if (_selectedAssets.isNotEmpty)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleSend,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: Text(
                      "Send ${_selectedAssets.length}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AssetEntityImage extends StatefulWidget {
  final AssetEntity asset;
  final bool isOriginal;
  final ThumbnailSize thumbnailSize;
  final BoxFit fit;

  const AssetEntityImage(
    this.asset, {
    super.key,
    this.isOriginal = false,
    this.thumbnailSize = const ThumbnailSize.square(200),
    this.fit = BoxFit.cover,
  });

  @override
  State<AssetEntityImage> createState() => _AssetEntityImageState();
}

class _AssetEntityImageState extends State<AssetEntityImage> {
  late Future<Uint8List?> _thumbnailFuture;

  @override
  void initState() {
    super.initState();
    _thumbnailFuture = widget.asset.thumbnailDataWithSize(widget.thumbnailSize);
  }

  @override
  void didUpdateWidget(AssetEntityImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset ||
        oldWidget.thumbnailSize != widget.thumbnailSize) {
      _thumbnailFuture = widget.asset.thumbnailDataWithSize(
        widget.thumbnailSize,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _thumbnailFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.data != null) {
          return Image.memory(snapshot.data!, fit: widget.fit);
        }
        return Container(color: Colors.grey[200]);
      },
    );
  }
}
