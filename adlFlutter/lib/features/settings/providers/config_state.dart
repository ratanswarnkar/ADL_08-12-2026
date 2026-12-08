import '../models/config_response.dart';

enum ConfigStatus {
  initial,
  loading,
  loaded,
  error,
}

class ConfigState {
  final ConfigStatus status;
  final ConfigResponse? config;
  final String? errorMessage;

  const ConfigState({
    this.status = ConfigStatus.initial,
    this.config,
    this.errorMessage,
  });

  ConfigState copyWith({
    ConfigStatus? status,
    ConfigResponse? config,
    String? errorMessage,
  }) {
    return ConfigState(
      status: status ?? this.status,
      config: config ?? this.config,
      errorMessage: errorMessage,
    );
  }

  bool get isLoading => status == ConfigStatus.loading;
  bool get isLoaded => status == ConfigStatus.loaded;
  bool get hasError => status == ConfigStatus.error;
  bool get hasConfig => config != null;
}

