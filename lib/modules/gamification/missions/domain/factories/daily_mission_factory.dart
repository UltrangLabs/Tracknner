import '../../../../../core/domain/types/app_uuid.dart';
import '../entities/daily_mission.dart';

/// Lo que necesita un factory para crear la misión de un día.
///
/// Es una clase y no parámetros sueltos para sumar datos nuevos (como la
/// calidad de la mascota) sin cambiar la firma de los factories.
class MissionCreationContext {
  final AppUuid missionId;
  final AppUuid userId;
  final String assignedDate;
  final int petLevel;

  const MissionCreationContext({
    required this.missionId,
    required this.userId,
    required this.assignedDate,
    required this.petLevel,
  });
}

abstract interface class DailyMissionFactory {
  DailyMission create(MissionCreationContext context);
}
