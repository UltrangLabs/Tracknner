import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/di/injection_container.dart';
import '../../modules/gamification/gamification_module.dart';
import '../../modules/pet/pet_module.dart';
import '../../modules/profile/profile_module.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/reload_on_signal.dart';
import '../../shared/widgets/window_modal.dart';
import '../onboarding/controllers/onboarding_controller.dart';
import '../onboarding/widgets/onboarding_form.dart';
import '../router/constants/routes_path_constant.dart';
import 'constants/home_constants.dart';
import 'constants/home_keys.dart';
import 'controllers/home_controller.dart';
import 'widgets/beta_notice.dart';
import 'widgets/home_top_bar.dart';

class HomeScreen extends StatelessWidget {
  /// Avisa que se cerró una carrera, para recargar saldo, mascota y misión.
  final Listenable? refreshSignal;

  /// Avisa que se alimentó a la mascota aquí, para que otra pestaña refresque.
  final VoidCallback? onPetFed;

  const HomeScreen({super.key, this.refreshSignal, this.onPetFed});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeController>(
      create: _createController,
      child: Builder(
        builder: (context) => ReloadOnSignal(
          signal: refreshSignal,
          onSignal: context.read<HomeController>().load,
          child: Scaffold(
            backgroundColor: surfaceBackgroundColor,
            body: SafeArea(child: _HomeBody(onPetFed: onPetFed)),
          ),
        ),
      ),
    );
  }

  HomeController _createController(BuildContext context) {
    final controller = sl<HomeController>();

    Future<void>.microtask(controller.load);
    return controller;
  }
}

class _HomeBody extends StatefulWidget {
  final VoidCallback? onPetFed;

  const _HomeBody({required this.onPetFed});

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  static const double _modalWidth = 360.0;
  static const double _modalHeight = 640.0;

  // Evita abrir modales duplicados en cada redibujado.
  bool _isModalOpen = false;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();

    if (controller.isLoading || !controller.hasCheckedAccount) {
      return const Center(
        key: HomeKeys.loading,
        child: CircularProgressIndicator(color: primaryColor),
      );
    }

    if (controller.errorMessage != null) {
      return _HomeError(key: HomeKeys.error, message: controller.errorMessage!);
    }

    final data = controller.data;

    if (data == null) {
      _scheduleOnboardingModal(controller);
      return const SizedBox.expand();
    }

    return _HomeContent(
      key: HomeKeys.content,
      data: data,
      onPetFed: widget.onPetFed,
    );
  }

  void _scheduleOnboardingModal(HomeController controller) {
    if (_isModalOpen) {
      return;
    }
    _isModalOpen = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      WindowModal.show<void>(
        context: context,
        width: _modalWidth,
        height: _modalHeight,
        barrierDismissible: false,
        child: ChangeNotifierProvider<OnboardingController>(
          create: (_) => sl<OnboardingController>(),
          child: SingleChildScrollView(
            child: OnboardingForm(onCompleted: controller.load),
          ),
        ),
      ).whenComplete(() => _isModalOpen = false);
    });
  }
}

class _HomeError extends StatelessWidget {
  static const TextStyle _errorStyle = TextStyle(color: inputErrorColor);

  final String message;

  const _HomeError({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Error: $message',
        style: _errorStyle,
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  static final EdgeInsets _screenPadding = EdgeInsets.symmetric(
    horizontal: kAppSpacing.screenHorizontalPadding,
    vertical: kAppSpacing.screenVerticalPadding,
  );

  final HomeData data;
  final VoidCallback? onPetFed;

  const _HomeContent({super.key, required this.data, required this.onPetFed});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: _screenPadding,
      child: Column(
        children: [
          HomeTopBar(trailing: CoinBalanceChip(coins: data.user.virtualCoins)),
          SizedBox(height: kAppSpacing.spacingCompact),
          const BetaNotice(),
          SizedBox(height: kAppSpacing.spacingMedium),
          _HomeHeader(userName: data.user.name),
          SizedBox(height: kAppSpacing.spacingDefault),
          PetAvatar(imagePath: data.pet.imageAssetName),
          SizedBox(height: kAppSpacing.spacingSmall),
          PetProgressSection(
            level: data.pet.level,
            experience: data.pet.experience,
            requiredExperience: requiredExperienceFor(data.pet.level),
            isMaxLevel: isMaxLevel(data.pet.level),
            userId: data.user.id,
            coins: data.user.virtualCoins,
            onFed: () {
              context.read<HomeController>().refresh();
              onPetFed?.call();
            },
          ),
          SizedBox(height: kAppSpacing.spacingLarge),
          DailyMissionCard(
            targetDurationSeconds: switch (data.mission.goal) {
              ActiveTimeGoal(:final targetDuration) => targetDuration.inSeconds,
            },
            isCompleted: data.mission.isCompleted,
          ),
          SizedBox(height: kAppSpacing.spacingCompact),
          const _StartRunButton(),
          SizedBox(height: kAppSpacing.spacingCompact),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  static const TextStyle _subtitleStyle = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    color: tertiaryColor,
  );

  static const TextStyle _titleStyle = TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
  );

  final String userName;

  const _HomeHeader({required this.userName});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          kHomeStrings.companionSubtitle,
          style: _subtitleStyle,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: kAppSpacing.spacingTiny),
        Text(
          greetingFor(userName),
          style: _titleStyle,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _StartRunButton extends StatelessWidget {
  static const TextStyle _labelStyle = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.bold,
  );

  const _StartRunButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: textPrimaryColor,
          padding: EdgeInsets.symmetric(vertical: kAppSpacing.spacingCompact),
        ),
        icon: const Icon(Icons.directions_run_rounded),
        label: Text(kHomeStrings.startRunLabel, style: _labelStyle),
        onPressed: () => context.go(kRoutesPath.carrera),
      ),
    );
  }
}
