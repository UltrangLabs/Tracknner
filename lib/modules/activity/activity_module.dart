// 🚪 API Pública del módulo Activity
import 'tracking/di/tracking_di.dart';

export 'tracking/application/use_cases/finish_run_session_use_case.dart';
export 'tracking/application/use_cases/start_run_session_use_case.dart';
export 'tracking/domain/entities/active_run_session.dart';
export 'tracking/domain/entities/run_session.dart';
export 'tracking/domain/entities/run_session_state.dart';
export 'tracking/domain/entities/session_segment.dart';
export 'tracking/domain/services/run_session_rules.dart';

/// Registra en `sl` las features del módulo.
void registerActivityModule() {
  initTrackingDi();
}
