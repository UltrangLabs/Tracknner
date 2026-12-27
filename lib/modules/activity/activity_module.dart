// 🚪 API Pública del módulo Activity
import 'history/di/history_di.dart';
import 'tracking/di/tracking_di.dart';

export 'history/application/use_cases/get_latest_run_use_case.dart';
export 'history/application/use_cases/get_run_detail_use_case.dart';
export 'history/application/use_cases/get_run_history_use_case.dart';
export 'history/domain/dtos/in/get_run_detail_dto.dart';
export 'history/domain/entities/run_record.dart';
export 'history/presentation/constants/history_keys.dart';
export 'history/presentation/controllers/run_detail_controller.dart';
export 'history/presentation/controllers/run_history_controller.dart';
export 'history/presentation/controllers/today_runs_controller.dart';
export 'history/presentation/screens/run_detail_screen.dart';
export 'history/presentation/screens/run_history_screen.dart';
export 'history/presentation/widgets/run_history_card.dart';
export 'history/presentation/widgets/run_pet_slot.dart';
export 'history/presentation/widgets/today_runs_summary.dart';
export 'tracking/application/use_cases/finish_run_session_use_case.dart';
export 'tracking/application/use_cases/get_active_run_session_use_case.dart';
export 'tracking/application/use_cases/pause_run_session_use_case.dart';
export 'tracking/application/use_cases/record_earned_coins_use_case.dart';
export 'tracking/application/use_cases/record_run_pet_use_case.dart';
export 'tracking/application/use_cases/resume_run_session_use_case.dart';
export 'tracking/application/use_cases/start_run_session_use_case.dart';
export 'tracking/di/tracking_di.dart'
    show
        pauseRunSessionActionName,
        recordEarnedCoinsActionName,
        recordRunPetActionName,
        resumeRunSessionActionName,
        startRunSessionActionName;
export 'tracking/domain/dtos/in/record_earned_coins_dto.dart';
export 'tracking/domain/dtos/in/record_run_pet_dto.dart';
export 'tracking/domain/dtos/in/run_session_action_dto.dart';
export 'tracking/domain/dtos/in/start_run_session_dto.dart';
export 'tracking/domain/entities/active_run_session.dart';
export 'tracking/domain/entities/run_session.dart';
export 'tracking/domain/entities/run_session_state.dart';
export 'tracking/domain/entities/session_segment.dart';
export 'tracking/domain/services/run_session_rules.dart';
export 'tracking/presentation/companion/run_companion.dart';
export 'tracking/presentation/constants/tracking_keys.dart';
export 'tracking/presentation/controllers/active_session_controller.dart';
export 'tracking/presentation/controllers/run_ready_controller.dart';
export 'tracking/presentation/notifications/run_notifier.dart';
export 'tracking/presentation/screens/active_session_screen.dart';
export 'tracking/presentation/screens/run_ready_screen.dart';

/// Registra en `sl` las features del módulo.
void registerActivityModule() {
  initTrackingDi();
  initHistoryDi();
}
