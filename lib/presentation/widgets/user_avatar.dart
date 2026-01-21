import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final String? photoUrl;
  final double radius;

  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.radius = 20,
  });

  /// Get initials from name
  /// Examples: "Sara" -> "S", "Diadem Nath" -> "DN", "John Smith Jr" -> "JS"
  String _getInitials() {
    final parts = name.trim().split(' ');

    if (parts.isEmpty || name.trim().isEmpty) {
      return '?';
    }

    if (parts.length == 1) {
      // Single name: "Sara" -> "S"
      return parts[0][0].toUpperCase();
    } else {
      // Multiple names: "Diadem Nath" -> "DN"
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (photoUrl != null && photoUrl!.isNotEmpty) {
      // Show profile photo
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.cardBackground,
        backgroundImage: CachedNetworkImageProvider(photoUrl!),
      );
    } else {
      // Show initials
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.primary.withOpacity(0.1),
        child: Text(
          _getInitials(),
          style: TextStyle(
            fontSize: radius * 0.6, // Scale text with avatar size
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      );
    }
  }
}
