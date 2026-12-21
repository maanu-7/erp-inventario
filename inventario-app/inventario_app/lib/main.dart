import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_base.dart';
import 'screens/inventario_screen.dart';
import 'services/api_client.dart';

const apiKey = 'api_base_url';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final saved = await SharedPreferencesAsync().getString(apiKey);
  runApp(InventarioApp(initialUrl: saved ?? ApiClient.defaultBaseUrl));
}

class InventarioApp extends StatefulWidget {
  const InventarioApp({super.key, this.initialUrl = ApiClient.defaultBaseUrl});
  final String initialUrl;

  @override
  State<InventarioApp> createState() => _InventarioAppState();
}

class _InventarioAppState extends State<InventarioApp> {
  late String url = widget.initialUrl;

  Future<void> _save(String value) async {
    await SharedPreferencesAsync().setString(apiKey, value);
    if (mounted) setState(() => url = value);
  }

  @override
  Widget build(BuildContext context) => AppBase(
    key: ValueKey(url),
    url: url,
    home: InventarioScreen(url: url, onSave: _save),
  );
}
