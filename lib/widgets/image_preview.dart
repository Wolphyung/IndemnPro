import 'dart:io';
import 'package:flutter/material.dart';

class ImagePreview extends StatelessWidget {
  final String? imagePath;
  final VoidCallback? onDelete;

  const ImagePreview({super.key, this.imagePath, this.onDelete});

  @override
  Widget build(BuildContext context) {
    if (imagePath == null || imagePath!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(imagePath!),
            height: 150,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 150,
                color: Colors.grey.shade200,
                child: const Center(child: Icon(Icons.broken_image, size: 50)),
              );
            },
          ),
        ),
        if (onDelete != null)
          Positioned(
            top: 8,
            right: 8,
            child: CircleAvatar(
              backgroundColor: Colors.red,
              radius: 16,
              child: IconButton(
                icon: const Icon(Icons.close, size: 16, color: Colors.white),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
      ],
    );
  }
}
