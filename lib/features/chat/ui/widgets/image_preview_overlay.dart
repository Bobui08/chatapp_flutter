import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

class ImagePreviewOverlay extends StatefulWidget {
  final AssetEntity asset;
  final Function(File) onSend;
  final Function(File) onEditComplete;

  const ImagePreviewOverlay({
    super.key,
    required this.asset,
    required this.onSend,
    required this.onEditComplete,
  });

  @override
  State<ImagePreviewOverlay> createState() => _ImagePreviewOverlayState();
}

class _ImagePreviewOverlayState extends State<ImagePreviewOverlay> {
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    _loadFile();
  }

  Future<void> _loadFile() async {
    final file = await widget.asset.file;
    if (mounted) {
      setState(() {
        _imageFile = file;
      });
    }
  }

  Future<void> _openEditor() async {
    if (_imageFile == null) return;

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProImageEditor.file(
          _imageFile!,
          callbacks: ProImageEditorCallbacks(
            onImageEditingComplete: (Uint8List bytes) async {
              // Save edited image to a temporary file
              final tempDir = Directory.systemTemp;
              final tempFile = File(
                '${tempDir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.jpg',
              );
              await tempFile.writeAsBytes(bytes);

              if (mounted) {
                Navigator.pop(context); // Close editor
                widget.onEditComplete(tempFile);
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background dismiss
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(color: Colors.black.withOpacity(0.9)),
          ),

          // Image
          Center(
            child: _imageFile == null
                ? const CircularProgressIndicator(color: Colors.white)
                : InteractiveViewer(
                    child: Image.file(_imageFile!, fit: BoxFit.contain),
                  ),
          ),

          // Actions
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionButton(
                  icon: Ionicons.create_outline,
                  label: "Edit",
                  onTap: _openEditor,
                ),
                _ActionButton(
                  icon: Ionicons.send,
                  label: "Send",
                  color: Colors.blue,
                  onTap: () {
                    if (_imageFile != null) {
                      widget.onSend(_imageFile!);
                    }
                  },
                ),
              ],
            ),
          ),

          // Close button
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Ionicons.close, color: Colors.white, size: 30),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[800],
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
