class CliConfig {
  const CliConfig({required this.org, required this.platforms});

  factory CliConfig.fromJson(Map<String, dynamic> json) {
    return CliConfig(
      org: json['org'] as String? ?? 'com.example',
      platforms: json['platforms'] as String? ?? 'android,ios',
    );
  }

  final String org;
  final String platforms;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'org': org,
      'platforms': platforms,
    };
  }
}
