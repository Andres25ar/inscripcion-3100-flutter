import 'package:flutter/material.dart';
import '../../config/theme/app_theme.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const CustomAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min, // 👈 Clave para que quede perfectamente centrado
        children: [
          CircleAvatar(
            radius: 20, // tamaño del círculo
            backgroundImage: const AssetImage('assets/images/logo2.png'),
            backgroundColor: Colors.transparent, // fondo transparente
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      centerTitle: true,
      backgroundColor: AppTheme.primaryColor,
      // Aseguramos que los íconos (como la flecha de volver o el menú) sean blancos
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}