import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/theme/app_theme.dart';
import '../../../core/services/toast_service.dart';
import '../../../data/models/notification/notification_request_model.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/notification_provider.dart';
import '../../widget/custom_appbar.dart';
import '../../widget/custom_textfield.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final TextEditingController _userIdController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  Future<void> _showSendNotificationDialog() async {
    _userIdController.clear();
    _contentController.clear();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enviar Notificación'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: _userIdController,
                  label: 'ID del Tutor (Destinatario)',
                  icon: Icons.numbers,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _contentController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Mensaje',
                    prefixIcon: const Icon(Icons.message),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final userId = int.tryParse(_userIdController.text.trim());
                final content = _contentController.text.trim();

                if (userId == null || content.isEmpty) {
                  ToastService.error('Por favor completa todos los campos.');
                  return;
                }

                final request = NotificationRequestModel(
                  content: content,
                  userNotified: userId,
                );

                final token = context.read<AuthProvider>().token!;
                final success = await context.read<NotificationProvider>().sendNotification(request, token);

                if (success && mounted) {
                  ToastService.success('Notificación enviada con éxito');
                  Navigator.pop(context);
                } else if (mounted) {
                  final error = context.read<NotificationProvider>().errorMessage;
                  ToastService.error('Error al enviar: $error');
                }
              },
              child: const Text('Enviar'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Notificaciones'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryColor,
        onPressed: _showSendNotificationDialog,
        icon: const Icon(Icons.send, color: Colors.white),
        label: const Text('Redactar', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'No tienes notificaciones sin leer.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}