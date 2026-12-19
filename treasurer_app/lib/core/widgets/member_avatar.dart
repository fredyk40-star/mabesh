import 'dart:io';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';
import '../theme/gmpc_theme.dart';

/// Round member photo, or initials when no local or remote photo is available.
class MemberAvatar extends StatefulWidget {
  const MemberAvatar({
    super.key,
    required this.name,
    this.photoPath,
    this.photoUrl,
    this.radius = 24,
  });

  final String name;
  final String? photoPath;
  final String? photoUrl;
  final double radius;

  @override
  State<MemberAvatar> createState() => _MemberAvatarState();
}

class _MemberAvatarState extends State<MemberAvatar> {
  String? _signedUrl;

  @override
  void initState() {
    super.initState();
    _resolveRemotePhoto();
  }

  @override
  void didUpdateWidget(covariant MemberAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoUrl != widget.photoUrl ||
        oldWidget.photoPath != widget.photoPath) {
      _signedUrl = null;
      _resolveRemotePhoto();
    }
  }

  Future<void> _resolveRemotePhoto() async {
    final path = widget.photoUrl;
    if (path == null || path.isEmpty) return;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      if (mounted) setState(() => _signedUrl = path);
      return;
    }
    if (!AppConstants.hasSupabaseConfig) return;

    try {
      final signedUrl = await Supabase.instance.client.storage
          .from('member-photos')
          .createSignedUrl(path, 60 * 60 * 24 * 7);
      if (mounted) setState(() => _signedUrl = signedUrl);
    } catch (_) {
      // The avatar falls back to member initials if Storage is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.radius;
    final path = widget.photoPath;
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
    if (_signedUrl != null) {
      return Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          color: GmpcColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: GmpcColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          _signedUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _initialsAvatar(radius),
        ),
      );
    }
    return _initialsAvatar(radius);
  }

  Widget _initialsAvatar(double radius) {
    final trimmed = widget.name.trim();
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
