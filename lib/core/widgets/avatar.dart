import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imagePath;
  final double size;

  const ProfileAvatar({
    Key? key,
    this.imagePath = 'assets/images/cat.jfif',
    this.size = 84.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.blue.shade50,
        border: Border.all(
          color: Colors.blue.shade100,
          width: 1.5,
        ),
        image: imagePath != null
            ? DecorationImage(
          image: imagePath!.startsWith('http')
              ? NetworkImage(imagePath!) as ImageProvider
              : AssetImage(imagePath!),
          fit: BoxFit.cover,
        )
            : null,
      ),
      child: imagePath == null
          ? Icon(
        Icons.person,
        size: size * 0.6,
        color: Colors.grey.shade400,
      )
          : null,
    );
  }
}