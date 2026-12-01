import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:fixcampus/features/auth/models/app_user.dart';

/// Circular user avatar displaying profile photo if present, or initials fallback.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.user,
    this.radius = 36,
    this.showCameraBadge = false,
    this.onTap,
  });

  final AppUser? user;
  final double radius;
  final bool showCameraBadge;
  final VoidCallback? onTap;

  Uint8List? _decodePhoto(String? encoded) {
    if (encoded == null || encoded.isEmpty) return null;
    try {
      return base64Decode(encoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bytes = _decodePhoto(user?.photoBase64);
    final photoUrl = user?.photoUrl;

    ImageProvider? imageProvider;
    if (bytes != null) {
      imageProvider = MemoryImage(bytes);
    } else if (photoUrl != null && photoUrl.isNotEmpty) {
      imageProvider = NetworkImage(photoUrl);
    }

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: colorScheme.primaryContainer,
      backgroundImage: imageProvider,
      child: imageProvider == null
          ? Text(
              user?.initials ?? '?',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.6,
              ),
            )
          : null,
    );

    if (onTap == null && !showCameraBadge) return avatar;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          if (showCameraBadge)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colorScheme.surface, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
