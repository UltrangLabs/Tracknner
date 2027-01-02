import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../modules/pet/pet_module.dart';
import '../../../modules/profile/profile_module.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_theme.dart';
import '../constants/onboarding_constants.dart';
import '../constants/onboarding_keys.dart';
import '../controllers/onboarding_controller.dart';

/// Formulario de alta: une el selector de mascota (`pet`) y el campo de
/// nombre (`profile`), y delega el registro en [OnboardingController].
class OnboardingForm extends StatefulWidget {
  final VoidCallback onCompleted;

  const OnboardingForm({super.key, required this.onCompleted});

  @override
  State<OnboardingForm> createState() => _OnboardingFormState();
}

class _OnboardingFormState extends State<OnboardingForm> {
  static final BorderRadius _cardRadius = BorderRadius.all(
    Radius.circular(kOnboardingFormDimensions.cardRadius),
  );

  static final List<BoxShadow> _cardShadow = [
    BoxShadow(
      color: cardShadowColor,
      blurRadius: kOnboardingFormDimensions.shadowBlurRadius,
      offset: Offset(0, kOnboardingFormDimensions.shadowOffsetY),
    ),
  ];

  static final BoxDecoration _cardDecoration = BoxDecoration(
    color: cardBackgroundColor,
    borderRadius: _cardRadius,
    boxShadow: _cardShadow,
    border: const Border.fromBorderSide(BorderSide(color: navBorderColor)),
  );

  static const TextStyle _errorStyle = TextStyle(
    color: inputErrorColor,
    fontSize: 13.0,
    fontWeight: FontWeight.w600,
  );

  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<OnboardingController>();

    return Container(
      padding: EdgeInsets.all(kOnboardingFormDimensions.cardPadding),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const _FormHeader(),
          SizedBox(height: kAppSpacing.spacingDefault),
          PetCarouselBanner(
            selectedPetImage: controller.chosenPet.imagePath,
            onPetSelected: controller.choosePet,
          ),
          SizedBox(height: kAppSpacing.spacingMedium),
          if (controller.errorMessage != null) ...[
            Text(
              controller.errorMessage!,
              key: OnboardingKeys.error,
              style: _errorStyle,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: kAppSpacing.spacingTiny),
          ],
          UserNameField(
            controller: _nameController,
            focusNode: _nameFocusNode,
            errorText: controller.validationErrors[CreateUserDto.nameKey],
            onChanged: (_) => controller.clearFieldError(CreateUserDto.nameKey),
          ),
          SizedBox(height: kAppSpacing.spacingMedium),
          _SubmitButton(
            isLoading: controller.isLoading,
            onPressed: controller.isLoading
                ? null
                : () => _onSubmit(controller),
          ),
        ],
      ),
    );
  }

  Future<void> _onSubmit(OnboardingController controller) async {
    _nameFocusNode.unfocus();

    await controller.submit(userName: _nameController.text.trim());

    if (controller.data != null && mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      widget.onCompleted();
    }
  }
}

class _FormHeader extends StatelessWidget {
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 22.0,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
  );

  static const TextStyle _subtitleStyle = TextStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w500,
    color: textSecondaryColor,
  );

  const _FormHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kOnboardingStrings.formTitle, style: _titleStyle),
        SizedBox(height: kAppSpacing.spacingMicro),
        Text(kOnboardingStrings.formSubtitle, style: _subtitleStyle),
      ],
    );
  }
}

class _SubmitButton extends StatelessWidget {
  static final BorderRadius _buttonRadius = BorderRadius.all(
    Radius.circular(kOnboardingFormDimensions.submitButtonRadius),
  );

  static const TextStyle _buttonTextStyle = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.bold,
    color: whiteColor,
  );

  final bool isLoading;
  final VoidCallback? onPressed;

  const _SubmitButton({required this.isLoading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kOnboardingFormDimensions.submitButtonHeight,
      width: double.infinity,
      child: ElevatedButton(
        key: OnboardingKeys.submitButton,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: whiteColor,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: _buttonRadius),
        ),
        onPressed: onPressed,
        child: isLoading
            ? const SizedBox(
                height: 20.0,
                width: 20.0,
                child: CircularProgressIndicator(
                  strokeWidth: 2.0,
                  valueColor: AlwaysStoppedAnimation<Color>(whiteColor),
                ),
              )
            : Text(
                kOnboardingStrings.submitButtonText,
                style: _buttonTextStyle,
              ),
      ),
    );
  }
}
