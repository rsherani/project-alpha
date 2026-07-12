import '../services/alpha_controller_service.dart';
import '../services/logger_service.dart';

class AppInitializer {
  static Future<void> initialize() async {
    LoggerService.info("Project Alpha Initializing...");

    await AlphaControllerService.initialize();

    LoggerService.success("Project Alpha Ready");
  }
}
