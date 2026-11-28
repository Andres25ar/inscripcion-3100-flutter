import 'package:flutter/material.dart';

import 'custom_textfield.dart';

class HealthDetailsSection extends StatelessWidget {
  static const List<String> relationshipOptions = [
    'Padre',
    'Madre',
    'Tutor Legal',
    'Otro',
  ];

  final TextEditingController institutionController;
  final String? relationship;
  final ValueChanged<String?> onRelationshipChanged;
  final bool requiresPhone;
  final TextEditingController phoneController;

  final bool photoAuth;
  final ValueChanged<bool> onPhotoAuthChanged;

  // Salud
  final bool healthProblem;
  final ValueChanged<bool> onHealthChanged;
  final String? healthCertName;
  final VoidCallback onPickHealthCert;

  // Inclusión
  final bool inclusionStudent;
  final ValueChanged<bool> onInclusionChanged;
  final String? inclusionCertName;
  final VoidCallback onPickInclusionCert;

  // Contacto
  final bool contactImpediment;
  final ValueChanged<bool> onContactChanged;
  final String? contactCertName;
  final VoidCallback onPickContactCert;

  // Judicial
  final bool legalProceedings;
  final ValueChanged<bool> onLegalChanged;
  final String? legalCertName;
  final VoidCallback onPickLegalCert;

  const HealthDetailsSection({
    super.key,
    required this.institutionController,
    required this.relationship,
    required this.onRelationshipChanged,
    required this.requiresPhone,
    required this.phoneController,
    required this.photoAuth,
    required this.onPhotoAuthChanged,
    required this.healthProblem,
    required this.onHealthChanged,
    this.healthCertName,
    required this.onPickHealthCert,
    required this.inclusionStudent,
    required this.onInclusionChanged,
    this.inclusionCertName,
    required this.onPickInclusionCert,
    required this.contactImpediment,
    required this.onContactChanged,
    this.contactCertName,
    required this.onPickContactCert,
    required this.legalProceedings,
    required this.onLegalChanged,
    this.legalCertName,
    required this.onPickLegalCert,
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
            const Text(
              '2. Datos de la Inscripción',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              key: ValueKey(relationship),
              initialValue: relationship,
              decoration: _inputDecoration('Vínculo con el alumno', Icons.family_restroom),
              items: relationshipOptions
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: onRelationshipChanged,
              validator: (val) => val == null ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),

            if (requiresPhone) ...[
              CustomTextField(
                controller: phoneController,
                label: 'Teléfono de contacto',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (val) {
                  final v = val?.trim() ?? '';
                  if (v.isEmpty) return 'Ingrese su teléfono';
                  if (!RegExp(r'^\d{1,20}$').hasMatch(v)) {
                    return 'Teléfono inválido (solo números)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
            ],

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

            const Divider(),
            _conditionSection(
              title: '¿Posee problemas de salud?',
              enabled: healthProblem,
              onChanged: onHealthChanged,
              certName: healthCertName,
              onPickCert: onPickHealthCert,
              pickLabel: 'Adjuntar Certificado Médico',
            ),

            const Divider(),
            _conditionSection(
              title: '¿Es alumno de inclusión?',
              enabled: inclusionStudent,
              onChanged: onInclusionChanged,
              certName: inclusionCertName,
              onPickCert: onPickInclusionCert,
              pickLabel: 'Adjuntar Constancia de Inclusión',
            ),

            const Divider(),
            _conditionSection(
              title: '¿Posee impedimento de contacto?',
              enabled: contactImpediment,
              onChanged: onContactChanged,
              certName: contactCertName,
              onPickCert: onPickContactCert,
              pickLabel: 'Adjuntar Documentación Judicial',
            ),

            const Divider(),
            _conditionSection(
              title: '¿Alumno judicializado?',
              enabled: legalProceedings,
              onChanged: onLegalChanged,
              certName: legalCertName,
              onPickCert: onPickLegalCert,
              pickLabel: 'Adjuntar Documentación Legal',
            ),
          ],
        ),
      ),
    );
  }

  Widget _conditionSection({
    required String title,
    required bool enabled,
    required ValueChanged<bool> onChanged,
    required String? certName,
    required VoidCallback onPickCert,
    required String pickLabel,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          title: Text(title),
          value: enabled,
          onChanged: onChanged,
        ),
        if (enabled)
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
            child: OutlinedButton.icon(
              onPressed: onPickCert,
              icon: const Icon(Icons.upload_file),
              label: Text(certName ?? pickLabel),
            ),
          ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      prefixIcon: Icon(icon),
    );
  }
}
