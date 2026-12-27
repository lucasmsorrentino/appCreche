/// Configuração de build.
///
/// `flutter run --dart-define=API_URL=http://10.0.2.2:8000` liga o app à API.
/// Sem API_URL, o app roda em modo demonstração, com dados fictícios na memória.
class Config {
  static const apiUrl = String.fromEnvironment('API_URL');
  static bool get demo => apiUrl.isEmpty;
}
