import 'package:flutter/widgets.dart';

import '../../../../../core/domain/types/app_uuid.dart';

/// Muestra la mascota que acompañó una carrera. Lo llena `app/`, para que
/// `history` no importe `pet`.
typedef RunPetBuilder = Widget Function(BuildContext context, AppUuid petId);
