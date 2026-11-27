enum StateManagement {
  riverpod,
  bloc,
  cubit;

  static StateManagement fromString(String? value) {
    return StateManagement.values.firstWhere(
      (e) => e.name == value,
      orElse: () => StateManagement.riverpod,
    );
  }
}

class CliConfig {
  const CliConfig({
    required this.org,
    required this.platforms,
    this.defaultDirectory,
    this.stateManagement = StateManagement.riverpod,
    this.isFirstRun = true,
  });

  factory CliConfig.fromJson(Map<String, dynamic> json) {
    return CliConfig(
      org: json['org'] as String? ?? 'com.example',
      platforms: json['platforms'] as String? ??
          'android,ios,linux,macos,web,windows',
      defaultDirectory: json['default_directory'] as String?,
      stateManagement: StateManagement.fromString(
        json['state_management'] as String?,
      ),
      isFirstRun: json['is_first_run'] as bool? ?? true,
    );
  }

  final String org;
  final String platforms;
  final String? defaultDirectory;
  final StateManagement stateManagement;
  final bool isFirstRun;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'org': org,
      'platforms': platforms,
      'default_directory': defaultDirectory,
      'state_management': stateManagement.name,
      'is_first_run': isFirstRun,
    };
  }

  CliConfig copyWith({
    String? org,
    String? platforms,
    String? defaultDirectory,
    StateManagement? stateManagement,
    bool? isFirstRun,
  }) {
    return CliConfig(
      org: org ?? this.org,
      platforms: platforms ?? this.platforms,
      defaultDirectory: defaultDirectory ?? this.defaultDirectory,
      stateManagement: stateManagement ?? this.stateManagement,
      isFirstRun: isFirstRun ?? this.isFirstRun,
    );
  }
}
