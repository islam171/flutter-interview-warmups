class Env {
  const Env._();

  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');
  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'api.courseapp.example.com',
  );
  static const bool useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: true,
  );
}
