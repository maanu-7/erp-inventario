import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../services/api_exception.dart';

class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key, required this.url, required this.onSave});
  final String url;
  final Future<void> Function(String) onSave;

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  late final _url = TextEditingController(text: widget.url);
  final _form = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(_url.text.trim());
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la URL.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ajustes')),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Conexión con Inventario',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Usa la dirección del servidor del equipo, incluida la ruta /api. Se guardará en este dispositivo.',
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _url,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  enabled: !_saving,
                  decoration: const InputDecoration(
                    labelText: 'URL de la API',
                    prefixIcon: Icon(Icons.link),
                  ),
                  validator: (value) {
                    try {
                      ApiClient.parseBase(value ?? '');
                      return null;
                    } on ApiException catch (error) {
                      return error.message;
                    }
                  },
                  onFieldSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ActionChip(
                      label: const Text('Predeterminada'),
                      onPressed: _saving
                          ? null
                          : () => _url.text = ApiClient.defaultBaseUrl,
                    ),
                    ActionChip(
                      label: const Text('Emulador Android'),
                      onPressed: _saving
                          ? null
                          : () => _url.text = 'http://10.0.2.2:8082/api',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.check),
                  label: const Text('Guardar cambios'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
