import 'dart:async';

import 'package:control/control.dart';
import 'package:database/database.dart';
import 'package:l/l.dart';
import 'package:novaforge_starter/src/common/controller/controller_observer.dart';
import 'package:novaforge_starter/src/common/model/app_metadata.dart';
import 'package:novaforge_starter/src/common/model/dependencies.dart';
import 'package:novaforge_starter/src/common/util/screen_util.dart';
import 'package:novaforge_starter/src/constants/pubspec.yaml.g.dart';
import 'package:novaforge_starter/src/feature/developer/controller/logs_controller.dart';
import 'package:novaforge_starter/src/feature/developer/data/logs_datasource.dart';
import 'package:novaforge_starter/src/feature/developer/data/logs_repository.dart';
import 'package:novaforge_starter/src/feature/developer/service/logs_collector.dart';
import 'package:novaforge_starter/src/feature/initialization/platform/platform_initialization.dart';
import 'package:novaforge_starter/src/feature/settings/controller/application_settings_controller.dart';
import 'package:novaforge_starter/src/feature/settings/data/application_settings_datasource.dart';
import 'package:novaforge_starter/src/feature/settings/data/application_settings_repository.dart';
import 'package:novaforge_starter/src/feature/settings/model/application_settings.dart';
import 'package:platform_info/platform_info.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _InitializationStep = FutureOr<void> Function(Dependencies dependencies);

/// Initializes the app and returns a [Dependencies] object
Future<Dependencies> $initializeDependencies({void Function(int progress, String message)? onProgress}) async {
  final dependencies = Dependencies();
  final totalSteps = _initializationSteps.length;
  var currentStep = 0;
  for (final step in _initializationSteps.entries) {
    try {
      currentStep++;
      final percent = (currentStep * 100 ~/ totalSteps).clamp(0, 100);
      onProgress?.call(percent, step.key);
      l.v6('Initialization | $currentStep/$totalSteps ($percent%) | "${step.key}"');
      await step.value(dependencies);
    } on Object catch (error, stackTrace) {
      l.e('Initialization failed at step "${step.key}": $error', stackTrace);
      Error.throwWithStackTrace('Initialization failed at step "${step.key}": $error', stackTrace);
    }
  }
  return dependencies;
}

final Map<String, _InitializationStep> _initializationSteps = <String, _InitializationStep>{
  'Platform pre-initialization': (_) => $platformInitialization(),
  'Creating app metadata': (dependencies) => dependencies.appMetadata = AppMetadata(
    isWeb: platform.js,
    isRelease: platform.buildMode.release,
    appName: Pubspec.name,
    appVersion: Pubspec.version.representation,
    appVersionMajor: Pubspec.version.major,
    appVersionMinor: Pubspec.version.minor,
    appVersionPatch: Pubspec.version.patch,
    appBuildTimestamp: Pubspec.version.build.isNotEmpty
        ? (int.tryParse(Pubspec.version.build.firstOrNull ?? '-1') ?? -1)
        : -1,
    operatingSystem: platform.operatingSystem.name,
    processorsCount: platform.numberOfProcessors,
    appLaunchedTimestamp: DateTime.now(),
    locale: platform.locale,
    deviceVersion: platform.version,
    deviceScreenSize: ScreenUtil.screenSize().representation,
  ),
  'Observer state managment': (_) => Controller.observer = const ControllerObserver(),
  'Initializing analytics': (_) {},
  'Log app open': (_) {},
  'Get remote config': (_) {},
  'Restore settings': (_) {},
  'Initialize shared preferences': (dependencies) async =>
      dependencies.sharedPreferences = await SharedPreferences.getInstance(),
  'Connect to database': (dependencies) async => dependencies.database = SqlDatabase.defaults(),
  'Start logs collection': (dependencies) async {
    final logsRepository = LogsRepositoryImpl(LogsDatasourceImpl(SqlDatabaseSource(dependencies.database)));
    await LogsCollector(logsRepository: logsRepository).start();
    dependencies.logsController = LogsController(logsRepository: logsRepository);
  },
  // 'Migrate app from previous version': (dependencies) => AppMigrator.migrate(dependencies.database),
  'Prepare application settings controller': (dependencies) async {
    final applicationSettingsRepository = ApplicationSettingsRepositoryImpl(
      ApplicationSettingsDatasourceImpl(dependencies.sharedPreferences),
    );
    ApplicationSettings? applicationSettings;
    applicationSettings = await applicationSettingsRepository.getApplicationSettings();
    if (applicationSettings == null) {
      const defaultApplicationSettings = ApplicationSettings.defaultSettings;
      await applicationSettingsRepository.setApplicationSettings(defaultApplicationSettings);
      applicationSettings = defaultApplicationSettings;
    }
    final initialState = ApplicationSettingsState.idle(applicationSettings: applicationSettings);
    dependencies.applicationSettingsController = ApplicationSettingsController(
      applicaitonSettingsRepository: applicationSettingsRepository,
      initialState: initialState,
    );
  },
  'Log app initialized': (_) {},
};
