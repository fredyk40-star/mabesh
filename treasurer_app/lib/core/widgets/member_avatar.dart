import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/gmpc_theme.dart';

/// Round member photo, or initials when there is no local photo.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.name,
    this.photoPath,
    this.radius = 24,
  });

  final String name;
  final String? photoPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return Container(
          width: radius * 2,
          height: radius * 2,
          decoration: BoxDecoration(
            color: GmpcColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: GmpcColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.file(file, fit: BoxFit.contain),
        );
      }
    }
    final trimmed = name.trim();
    final initials = trimmed.isEmpty
        ? '?'
        : trimmed
            .split(RegExp(r'\s+'))
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();
    return CircleAvatar(
      radius: radius,
      backgroundColor: GmpcColors.primary.withValues(alpha: 0.12),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: radius * 0.62,
          fontWeight: FontWeight.w700,
          color: GmpcColors.primary,
        ),
      ),
    );
  }
}
