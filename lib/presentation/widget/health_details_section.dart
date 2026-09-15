import 'package:flutter/material.dart';
import 'custom_textfield.dart'; // Tu widget de texto personalizado



class HealthDetailsSection extends StatelessWidget {
  final TextEditingController institutionController;
  final bool photoAuth;
  final ValueChanged<bool> onPhotoAuthChanged;

  // Salud
  final bool healthProblem;
  final ValueChanged<bool> onHealthChanged;
  final TextEditingController healthDetailsController;

  // Inclusión
  final bool inclusionStudent;
  final ValueChanged<bool> onInclusionChanged;
  final TextEditingController inclusionDetailsController;
  final String? inclusionCertName;
  final VoidCallback onPickInclusionCert;

  // Judicial
  final bool legalProceedings;
  final ValueChanged<bool> onLegalChanged;
  final TextEditingController legalDetailsController;
  final String? legalCertName;
  final VoidCallback onPickLegalCert;

  // Contacto
  final bool contactImpediment;
  final ValueChanged<bool> onContactChanged;
  final TextEditingController contactDetailsController;

  const HealthDetailsSection({
    super.key,
    required this.institutionController,
    required this.photoAuth,
    required this.onPhotoAuthChanged,
    required this.healthProblem,
    required this.onHealthChanged,
    required this.healthDetailsController,
    required this.inclusionStudent,
    required this.onInclusionChanged,
    required this.inclusionDetailsController,
    this.inclusionCertName,
    required this.onPickInclusionCert,
    required this.legalProceedings,
    required this.onLegalChanged,
    required this.legalDetailsController,
    this.legalCertName,
    required this.onPickLegalCert,
    required this.contactImpediment,
    required this.onContactChanged,
    required this.contactDetailsController,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('2. Datos de la Inscripción', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            CustomTextField(
              controller: institutionController,
              label: 'Establecimiento de procedencia',
              icon: Icons.account_balance,
            ),
            const SizedBox(height: 16),

            SwitchListTile(
              title: const Text('¿Autoriza uso de imagen institucional?'),
              value: photoAuth,
              onChanged: onPhotoAuthChanged,
            ),

            // --- SECCIÓN SALUD ---
            const Divider(),
            SwitchListTile(
              title: const Text('¿Posee problemas de salud?'),
              value: healthProblem,
              onChanged: onHealthChanged,
            ),
            if (healthProblem)
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: CustomTextField(
                  controller: healthDetailsController,
                  label: 'Especifique el problema de salud',
                  icon: Icons.medical_services,
                  validator: (val) => val!.isEmpty ? 'Requerido' : null,
                ),
              ),

            // --- SECCIÓN INCLUSIÓN ---
            const Divider(),
            SwitchListTile(
              title: const Text('¿Es alumno de inclusión?'),
              value: inclusionStudent,
              onChanged: onInclusionChanged,
            ),
            if (inclusionStudent)
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      controller: inclusionDetailsController,
                      label: 'Observaciones / Detalles',
                      icon: Icons.accessibility_new,
                      validator: (val) => val!.isEmpty ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: onPickInclusionCert,
                      icon: const Icon(Icons.upload_file),
                      label: Text(inclusionCertName ?? 'Adjuntar Certificado de Discapacidad'),
                    ),
                  ],
                ),
              ),

            // --- SECCIÓN JUDICIAL ---
            const Divider(),
            SwitchListTile(
              title: const Text('¿Alumno Judicializado?'),
              value: legalProceedings,
              onChanged: onLegalChanged,
            ),
            if (legalProceedings)
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      controller: legalDetailsController,
                      label: 'Observaciones / Detalles legales',
                      icon: Icons.gavel,
                      validator: (val) => val!.isEmpty ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: onPickLegalCert,
                      icon: const Icon(Icons.upload_file),
                      label: Text(legalCertName ?? 'Adjuntar Documentación Judicial'),
                    ),
                  ],
                ),
              ),

            // --- SECCIÓN IMPEDIMENTO CONTACTO ---
            const Divider(),
            SwitchListTile(
              title: const Text('¿Posee impedimento de contacto?'),
              value: contactImpediment,
              onChanged: onContactChanged,
            ),
            if (contactImpediment)
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: CustomTextField(
                  controller: contactDetailsController,
                  label: '¿Con quién? Especifique',
                  icon: Icons.block,
                  validator: (val) => val!.isEmpty ? 'Requerido' : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}