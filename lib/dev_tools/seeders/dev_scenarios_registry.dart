import 'dev_scenario.dart';
import 'scenarios/activity/history/run_history_scenarios.dart';
import 'scenarios/pet/pet_core/pet_progression_scenarios.dart';

/// Única lista de escenarios de desarrollo. Todo escenario nuevo se agrega aquí.
const List<DevScenario> kDevScenarios = [
  ...petProgressionScenarios,
  ...runHistoryScenarios,
];
