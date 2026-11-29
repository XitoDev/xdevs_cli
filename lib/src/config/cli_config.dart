import 'package:xdevs_cli/src/config/cli_options.dart';

const defaultOrg = 'com.example';
const defaultPlatforms = 'android,ios,linux,macos,web,windows';
const StateManagement defaultStateManagement = StateManagement.riverpod;
const UiStyle defaultUiStyle = UiStyle.adaptive;

class CliConfig {
  const CliConfig({
    this.org = defaultOrg,
    this.platforms = defaultPlatforms,
    this.stateManagement = defaultStateManagement,
    this.ui = defaultUiStyle,
  });

  factory CliConfig.fromJson(Map<String, dynamic> json) {
    return CliConfig(
      org: json['org'] as String? ?? defaultOrg,
      platforms: json['platforms'] as String? ?? defaultPlatforms,
      stateManagement:
          stateManagementFrom(json['stateManagement'] as String?) ??
          defaultStateManagement,
      ui: uiStyleFrom(json['ui'] as String?) ?? defaultUiStyle,
    );
  }

  final String org;
  final String platforms;
  final StateManagement stateManagement;
  final UiStyle ui;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'org': org,
      'platforms': platforms,
      'stateManagement': stateManagement.value,
      'ui': ui.value,
    };
  }
}
