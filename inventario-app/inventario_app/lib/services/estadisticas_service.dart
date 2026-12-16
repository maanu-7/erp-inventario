import '../models/estadisticas.dart';
import 'api_client.dart';
import 'api_exception.dart';

class EstadisticasService {
  final ApiClient _api;
  EstadisticasService(this._api);

  Future<Estadisticas> obtener() async {
    final datos = await _api.get('estadisticas');
    try {
      return Estadisticas.fromJson(datos);
    } on FormatException {
      throw const ApiException('La respuesta de estadísticas no es válida.');
    }
  }
}
