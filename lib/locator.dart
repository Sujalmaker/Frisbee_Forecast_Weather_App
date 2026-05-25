import 'package:get_it/get_it.dart';
import 'core/services/api_client.dart';
import 'core/services/weather_service.dart';
import 'core/repositories/weather_repositories.dart';

final locator = GetIt.instance;

void setupLocator() {
  locator.registerLazySingleton<ApiClient>(() => ApiClient());
  locator.registerLazySingleton<WeatherService>(
    () => WeatherService(apiClient: locator<ApiClient>()),
  );
  locator.registerLazySingleton<WeatherRepository>(
    () => WeatherRepository(apiClient: locator<ApiClient>()),
  );
}