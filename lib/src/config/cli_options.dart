enum StateManagement { riverpod, minimalMvn }

extension StateManagementValue on StateManagement {
  String get value => switch (this) {
    StateManagement.riverpod => 'riverpod',
    StateManagement.minimalMvn => 'minimal_mvn',
  };
}

StateManagement? stateManagementFrom(String? value) {
  for (final option in StateManagement.values) {
    if (option.value == value) return option;
  }
  return null;
}

enum UiStyle { material, cupertino, adaptive }

extension UiStyleValue on UiStyle {
  String get value => switch (this) {
    UiStyle.material => 'material',
    UiStyle.cupertino => 'cupertino',
    UiStyle.adaptive => 'adaptive',
  };
}

UiStyle? uiStyleFrom(String? value) {
  for (final option in UiStyle.values) {
    if (option.value == value) return option;
  }
  return null;
}
