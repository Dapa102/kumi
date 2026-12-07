import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Circular avatar that falls back to the user's initial when the remote
/// picture is missing or fails to load.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.pictureUrl,
    this.radius = 22,
  });

  final String name;
  final String? pictureUrl;
  final double radius;

  String get _initial =>
      name.trim().isEmpty ? 'K' : name.trim().characters.first.toUpperCase();

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final url = pictureUrl;

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url == null || url.isEmpty
            ? _InitialAvatar(initial: _initial, radius: radius)
            : Image.network(
                url,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (context, error, stackTrace) =>
                    _InitialAvatar(initial: _initial, radius: radius),
              ),
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.initial, required this.radius});

  final String initial;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.claySoft,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: radius * 0.85,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}
