// lib/widgets/profile_photo_widget.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfilePhotoWidget extends StatelessWidget {
  final String? imageUrl; // URL фотографии. Если null, отображается заглушка.
  final Uint8List? imageBytes; // Локальные байты изображения.
  final double height;
  final double width;
  final BoxFit fit;
  final VoidCallback? onTap; // Действие при нажатии на фото.

  const ProfilePhotoWidget({
    Key? key,
    this.imageUrl,
    this.imageBytes,
    this.height = 400,
    this.width = double.infinity,
    this.fit = BoxFit.cover,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // Если задано действие при нажатии.
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: imageBytes != null
              ? Image.memory(
                  imageBytes!,
                  width: double.infinity,
                  fit: fit,
                )
              : imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: imageUrl!,
                      width: double.infinity,
                      fit: fit,
                      placeholder: (context, url) => Container(
                        color: const Color.fromARGB(255, 129, 129, 128),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    )
                  : Container(
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(
                          Icons.photo,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
                    ),
        ),
      ),
    );
  }
}
