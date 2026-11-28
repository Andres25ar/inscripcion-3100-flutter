import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/theme/app_theme.dart';
import '../../../core/services/toast_service.dart';
import '../../../data/models/user/change_role_request_model.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/user_admin_provider.dart';
import '../../widget/custom_appbar.dart';

class StaffPage extends StatefulWidget {
  const StaffPage({super.key});

  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> {
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();

      _isAdmin = auth.role== 'ADMINISTRADOR' || auth.role == 'ROLE_ADMINISTRADOR';
      //_isAdmin = auth.user?.roles == 'ADMINISTRADOR' || auth.user?.roles == 'ROLE_ADMINISTRADOR';

      final provider = context.read<UserAdminProvider>();

      // Todos pueden ver el Staff
      provider.fetchStaff(auth.token!);

      // Solo el Admin descarga la lista de todos los usuarios
      if (_isAdmin) {
        provider.fetchAllUsers(auth.token!);
      }
    });
  }

  // --- MODAL PARA CAMBIAR EL ROL (SOLO ADMIN) ---
  Future<void> _showChangeRoleDialog(int userId, String currentRole, String userName) async {
    String selectedRole = currentRole;
    final roles = ['TUTOR', 'SECRETARIO', 'ADMINISTRADOR'];

    // Por si el backend manda un rol que no está en la lista (ej. nulo), evitamos que crashee
    if (!roles.contains(selectedRole)) selectedRole = 'TUTOR';

    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) {
          return StatefulBuilder(
              builder: (context, setStateDialog) {
                return AlertDialog(
                  title: const Text('Cambiar Rol de Usuario'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Usuario: $userName', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      const Text('Selecciona el nuevo rol:'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedRole,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                        onChanged: (val) {
                          if (val != null) setStateDialog(() => selectedRole = val);
                        },
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Guardar'),
                    ),
                  ],
                );
              }
          );
        }
    );

    // Si el Admin presionó "Guardar"
    if (confirm == true && mounted) {
      final auth = context.read<AuthProvider>();
      final request = ChangeRoleRequestModel(userId: userId, newRole: selectedRole);

      final success = await context.read<UserAdminProvider>().changeRole(request, auth.token!);

      if (success && mounted) {
        ToastService.success('Rol actualizado correctamente');
        // Nota: En tu UserAdminProvider ya configuramos que llame a fetchAllUsers() automáticamente tras un éxito.
      } else if (mounted) {
        final error = context.read<UserAdminProvider>().errorMessage;
        ToastService.error('Error al cambiar rol: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isAdmin) {
      // VISTA PARA ADMINISTRADOR (Con Pestañas)
      return DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Gestión de Usuarios'),
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            bottom: const TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: AppTheme.accentColor,
              tabs: [
                Tab(icon: Icon(Icons.school), text: 'Personal Escolar'),
                Tab(icon: Icon(Icons.people), text: 'Todos los Usuarios'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildStaffList(),
              _buildAllUsersList(),
            ],
          ),
        ),
      );
    } else {
      // VISTA PARA SECRETARIO (Solo Lista)
      return Scaffold(
        appBar: const CustomAppBar(title: 'Personal Escolar'),
        body: _buildStaffList(),
      );
    }
  }

  // --- WIDGET: LISTA DE STAFF ---
  Widget _buildStaffList() {
    return Consumer<UserAdminProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.staffList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.staffList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.group_off, size: 60, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                const Text('No hay personal registrado.'),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.staffList.length,
          itemBuilder: (context, index) {
            final staff = provider.staffList[index];

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor,
                  child: Text(
                    // Asumimos que ya corregiste firtname a firstName como te sugerí ;)
                    staff.firstName.isNotEmpty ? staff.firstName.substring(0, 1).toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text('${staff.firstName} ${staff.lastName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('Rol: ${staff.role}', style: const TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.bold)),
                    Text('Tel: ${staff.numberPhone}'),
                    Text(staff.email),
                  ],
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }

  // --- WIDGET: LISTA DE TODOS LOS USUARIOS (CON BOTÓN DE CAMBIO DE ROL) ---
  Widget _buildAllUsersList() {
    return Consumer<UserAdminProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.allUsers.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.allUsers.length,
          itemBuilder: (context, index) {
            final user = provider.allUsers[index];

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text('${user.firstName} ${user.lastName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.userEmail),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Rol actual: ${user.role}', style: TextStyle(color: Colors.grey.shade800)),
                    ),
                  ],
                ),
                trailing: OutlinedButton.icon(
                  icon: const Icon(Icons.manage_accounts, size: 18),
                  label: const Text('Cambiar'),
                  onPressed: () {
                    _showChangeRoleDialog(user.userId, user.role.toString(), '${user.firstName} ${user.lastName}');
                  },
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }
}