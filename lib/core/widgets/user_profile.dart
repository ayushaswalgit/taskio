import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class UserProfile extends StatelessWidget {
  const UserProfile({
    super.key,
    this.profilePic,
    required this.name,
    this.size = 50,
  });

  final String? profilePic;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (profilePic == null || profilePic!.isEmpty) {
      return _initialAvatar();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: CachedNetworkImage(
        imageUrl: profilePic!,
        height: size,
        width: size,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => _initialAvatar(),
      ),
    );
  }

  Widget _initialAvatar() {
    return CircleAvatar(
      radius: size / 2,
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
      ),
    );
  }
}