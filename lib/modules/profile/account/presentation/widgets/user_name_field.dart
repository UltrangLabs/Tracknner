import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../constants/account_constants.dart';
import '../constants/account_keys.dart';

class UserNameField extends StatelessWidget {
  static final BorderRadius _inputRadius = BorderRadius.all(
    Radius.circular(kUserNameFieldDimensions.inputBorderRadius),
  );

  static final OutlineInputBorder _enabledBorder = OutlineInputBorder(
    borderRadius: _inputRadius,
    borderSide: BorderSide(
      color: inputBorderColor,
      width: kUserNameFieldDimensions.inputBorderWidth,
    ),
  );

  static final OutlineInputBorder _focusedBorder = OutlineInputBorder(
    borderRadius: _inputRadius,
    borderSide: BorderSide(
      color: primaryColor,
      width: kUserNameFieldDimensions.inputBorderWidth,
    ),
  );

  static final OutlineInputBorder _errorBorder = OutlineInputBorder(
    borderRadius: _inputRadius,
    borderSide: BorderSide(
      color: inputErrorColor,
      width: kUserNameFieldDimensions.inputBorderWidth,
    ),
  );

  static const TextStyle _labelStyle = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    color: textPrimaryColor,
  );

  static const TextStyle _hintStyle = TextStyle(
    fontSize: 14.0,
    color: navInactiveColor,
  );

  static const TextStyle _helperStyle = TextStyle(
    fontSize: 12.0,
    color: textSecondaryColor,
  );

  final TextEditingController controller;
  final FocusNode focusNode;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const UserNameField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kUserNameFieldStrings.nameLabel, style: _labelStyle),
        SizedBox(height: kAppSpacing.spacingTiny),
        TextField(
          key: AccountKeys.userNameField,
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          style: const TextStyle(
            fontSize: 15.0,
            color: textPrimaryColor,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: kUserNameFieldStrings.nameHint,
            hintStyle: _hintStyle,
            helperText: errorText == null
                ? kUserNameFieldStrings.nameHelper
                : null,
            helperStyle: _helperStyle,
            errorText: errorText,
            prefixIcon: Icon(
              Icons.person_outline_rounded,
              color: primaryColor,
              size: kUserNameFieldDimensions.inputIconSize,
            ),
            filled: true,
            fillColor: whiteColor,
            contentPadding: EdgeInsets.symmetric(
              horizontal:
                  kUserNameFieldDimensions.inputContentPaddingHorizontal,
              vertical: kUserNameFieldDimensions.inputContentPaddingVertical,
            ),
            enabledBorder: _enabledBorder,
            focusedBorder: _focusedBorder,
            errorBorder: _errorBorder,
            focusedErrorBorder: _errorBorder,
          ),
        ),
      ],
    );
  }
}
