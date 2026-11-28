import 'package:flutter/material.dart';
import '../../config/theme/app_theme.dart';

class DashboardCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final String? subtitle;
  final String? imageUrl;
  final VoidCallback? onTap;

  const DashboardCard({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.imageUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.surfaceColor, // Fondo blanco institucional
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (imageUrl != null)
                CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(imageUrl!),
                )
              else if (icon != null)
                Icon(
                  icon,
                  size: 50,
                  color: AppTheme.primaryColor, // Ícono azul institucional
                ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textMain, // Texto principal azul oscuro
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600, // Subtítulo gris
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
