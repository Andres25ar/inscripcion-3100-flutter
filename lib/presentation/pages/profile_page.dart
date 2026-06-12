
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../Data/providers/auth_provider.dart';
import '../../Data/providers/user_provider.dart';
import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';


class ProfilePage extends StatefulWidget {

  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() =>
      _ProfilePageState();
}

class _ProfilePageState
    extends State<ProfilePage> {

  final _formKey =
  GlobalKey<FormState>();

  late TextEditingController
  _nameController;

  late TextEditingController
  _lastnameController;

  late TextEditingController
  _phoneController;

  File? image;

  @override
  void initState() {

    super.initState();

    final user =
    context.read<AuthProvider>().user!;

    _nameController =
        TextEditingController(
          text: user.name,
        );

    _lastnameController =
        TextEditingController(
          text: user.lastname,
        );

    _phoneController =
        TextEditingController(
          text: user.phone ?? '',
        );
  }

  Future<void> pickImage() async {

    final picker = ImagePicker();

    final picked =
    await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (picked == null) return;

    setState(() {
      image = File(picked.path);
    });
  }

  Future<void> updateUser() async {

    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    try {

      final authProvider =
      context.read<AuthProvider>();

      await context
          .read<UserProvider>()
          .updateUser(
        authProvider:
        authProvider,
        name:
        _nameController.text.trim(),
        lastname:
        _lastnameController.text
            .trim(),
        phone:
        _phoneController.text.trim(),
        image: image,
      );

      ToastService.success(
        'Perfil actualizado',
      );

    } catch (e) {

      ToastService.error(
        e.toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final user =
    context.watch<AuthProvider>().user!;

    final userProvider =
    context.watch<UserProvider>();

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Mi Perfil',
        ),
      ),

      body: SingleChildScrollView(

        padding:
        const EdgeInsets.all(20),

        child: Form(

          key: _formKey,

          child: Column(

            children: [

              GestureDetector(

                onTap: pickImage,

                child: CircleAvatar(

                  radius: 55,

                  backgroundImage:
                  image != null
                      ? FileImage(image!)
                      : user.image != null
                      ? NetworkImage(
                    user.image!,
                  )
                      : null,

                  child:
                  image == null &&
                      user.image ==
                          null
                      ? const Icon(
                    Icons.person,
                    size: 50,
                  )
                      : null,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              const Text(
                'Cambiar foto',
              ),

              const SizedBox(
                height: 30,
              ),

              CustomTextField(
                controller:  _nameController,
                label: 'Nombre',
                icon: Icons.person,
                validator: Validators.required,
              ),

              const SizedBox(
                height: 20,
              ),

              CustomTextField(
                controller: _lastnameController,
                label: 'Apellido',
                icon: Icons.badge,
                validator: Validators.required,
              ),

              const SizedBox(
                height: 20,
              ),

              CustomTextField(
                controller: _phoneController,
                label: 'Teléfono',
                icon: Icons.phone,
                validator: Validators.required,
              ),

              const SizedBox(
                height: 30,
              ),

              CustomButton(
                text: 'ACTUALIZAR',
                loading: userProvider.isLoading,
                onPressed: updateUser,
              ),
            ],
          ),
        ),
      ),
    );
  }
}