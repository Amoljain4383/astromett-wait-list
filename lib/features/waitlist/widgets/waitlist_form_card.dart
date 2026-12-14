import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/waitlist_exception.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/primary_pill_button.dart';
import '../models/waitlist_registration.dart';
import '../services/waitlist_service.dart';
import '../validators/waitlist_validator.dart';

/// Waitlist registration card matching the form fields, validation, and
/// feedback states from `home.html`.
///
/// Connected to [WaitlistService] (using `SupabaseWaitlistRepository` by default).
class WaitlistFormCard extends StatefulWidget {
  const WaitlistFormCard({
    super.key,
    required this.fullNameFocusNode,
    this.waitlistService,
    this.onSubmitted,
    this.onMockSubmitted,
  });

  final FocusNode fullNameFocusNode;
  final WaitlistService? waitlistService;
  final ValueChanged<WaitlistRegistration>? onSubmitted;
  final ValueChanged<WaitlistRegistration>? onMockSubmitted;

  @override
  State<WaitlistFormCard> createState() => _WaitlistFormCardState();
}

class _WaitlistFormCardState extends State<WaitlistFormCard> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();
  final _cityController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _ageFocusNode = FocusNode();

  String _selectedCountryCode = '+91';
  String? _selectedGender;
  String? _willingToPay;
  bool _promoConsent = false;

  bool _isSubmitting = false;
  bool _isSuccess = false;
  bool _lastIsMockSubmission = false;
  String? _errorMessage;

  bool _fullNameInvalid = false;
  bool _emailInvalid = false;
  bool _phoneInvalid = false;
  bool _ageInvalid = false;
  bool _cityInvalid = false;

  late final WaitlistService _defaultService = WaitlistService();
  WaitlistService get _service => widget.waitlistService ?? _defaultService;

  WaitlistRegistration? _lastSubmittedRegistration;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _cityController.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    _ageFocusNode.dispose();
    super.dispose();
  }

  void _clearFieldError({
    bool fullName = false,
    bool email = false,
    bool phone = false,
    bool age = false,
    bool city = false,
  }) {
    setState(() {
      if (fullName) _fullNameInvalid = false;
      if (email) _emailInvalid = false;
      if (phone) _phoneInvalid = false;
      if (age) _ageInvalid = false;
      if (city) _cityInvalid = false;
      _errorMessage = null;
    });
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    final validation = WaitlistValidator.validate(
      fullName: _fullNameController.text,
      email: _emailController.text,
      countryCode: _selectedCountryCode,
      phoneRaw: _phoneController.text,
      ageRaw: _ageController.text,
      gender: _selectedGender,
      city: _cityController.text,
      willingToPayForExtraFeatures: _willingToPay,
    );

    setState(() {
      _fullNameInvalid = validation.fullNameInvalid;
      _emailInvalid = validation.emailInvalid;
      _phoneInvalid = validation.phoneInvalid;
      _ageInvalid = validation.ageInvalid;
      _cityInvalid = validation.cityInvalid;
      _errorMessage = validation.errorMessage;
    });

    if (!validation.isValid) {
      if (validation.fullNameInvalid) {
        widget.fullNameFocusNode.requestFocus();
      } else if (validation.emailInvalid) {
        _emailFocusNode.requestFocus();
      } else if (validation.phoneInvalid) {
        _phoneFocusNode.requestFocus();
      } else if (validation.ageInvalid) {
        _ageFocusNode.requestFocus();
      }
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await _service.register(
      fullName: _fullNameController.text,
      email: _emailController.text,
      countryCode: _selectedCountryCode,
      phoneRaw: _phoneController.text,
      ageRaw: _ageController.text,
      gender: _selectedGender,
      city: _cityController.text,
      promoConsent: _promoConsent,
      willingToPayForExtraFeatures: _willingToPay,
    );

    if (!mounted) return;

    if (result.isSuccess && result.registration != null) {
      widget.onSubmitted?.call(result.registration!);
      if (result.isMockSubmission) {
        widget.onMockSubmitted?.call(result.registration!);
      }
      setState(() {
        _isSubmitting = false;
        _isSuccess = true;
        _lastIsMockSubmission = result.isMockSubmission;
        _lastSubmittedRegistration = result.registration;
      });
    } else {
      setState(() {
        _isSubmitting = false;
        _errorMessage = result.errorMessage ??
            'Something went wrong. Please try again in a moment.';
        if (result.errorCode == WaitlistErrorCode.duplicateEmail) {
          _emailInvalid = true;
        } else if (result.errorCode == WaitlistErrorCode.duplicatePhoneNumber) {
          _phoneInvalid = true;
        }
      });
    }
  }

  void _resetForm() {
    _fullNameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _ageController.clear();
    _cityController.clear();
    setState(() {
      _selectedCountryCode = '+91';
      _selectedGender = null;
      _willingToPay = null;
      _promoConsent = false;
      _isSubmitting = false;
      _isSuccess = false;
      _lastIsMockSubmission = false;
      _errorMessage = null;
      _fullNameInvalid = false;
      _emailInvalid = false;
      _phoneInvalid = false;
      _ageInvalid = false;
      _cityInvalid = false;
      _lastSubmittedRegistration = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isSmUp = screenWidth >= AppSpacing.breakpointSm;
    final cardPadding = isSmUp ? 32.0 : 24.0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      padding: EdgeInsets.all(cardPadding),
      child: _isSuccess ? _buildSuccessState() : _buildFormState(isSmUp),
    );
  }

  Widget _buildFormState(bool isSmUp) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Join the Waitlist',
          style: AppTypography.headlineTitleLg(color: AppColors.onSurface),
        ),
        const SizedBox(height: 4),
        Text(
          'Reserve your early-access spot for our launch.',
          style: AppTypography.labelLg(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 20),

        // Full Name (Required)
        _FieldLabel(label: 'Full Name', required: true),
        const SizedBox(height: 6),
        _WaitlistTextField(
          key: const Key('waitlist-full-name'),
          controller: _fullNameController,
          focusNode: widget.fullNameFocusNode,
          hintText: 'Enter your full name',
          keyboardType: TextInputType.name,
          autofillHints: const [AutofillHints.name],
          textInputAction: TextInputAction.next,
          isInvalid: _fullNameInvalid,
          enabled: !_isSubmitting,
          onChanged: (_) => _clearFieldError(fullName: true),
        ),
        const SizedBox(height: 16),

        // Email Address (Required)
        _FieldLabel(label: 'Email Address', required: true),
        const SizedBox(height: 6),
        _WaitlistTextField(
          key: const Key('waitlist-email'),
          controller: _emailController,
          focusNode: _emailFocusNode,
          hintText: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
          isInvalid: _emailInvalid,
          enabled: !_isSubmitting,
          onChanged: (_) => _clearFieldError(email: true),
        ),
        const SizedBox(height: 16),

        // Phone Number with Country Code (Required, Default +91)
        _FieldLabel(label: 'Phone Number', required: true),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 112,
              child: _CountryCodeDropdown(
                key: const Key('waitlist-country-code'),
                value: _selectedCountryCode,
                enabled: !_isSubmitting,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCountryCode = value);
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _WaitlistTextField(
                key: const Key('waitlist-phone'),
                controller: _phoneController,
                focusNode: _phoneFocusNode,
                hintText: '98765 43210',
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                textInputAction: TextInputAction.next,
                isInvalid: _phoneInvalid,
                enabled: !_isSubmitting,
                onChanged: (_) => _clearFieldError(phone: true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Age & Gender
        if (isSmUp)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildAgeField()),
              const SizedBox(width: 16),
              Expanded(child: _buildGenderField()),
            ],
          )
        else ...[
          _buildAgeField(),
          const SizedBox(height: 16),
          _buildGenderField(),
        ],
        const SizedBox(height: 16),

        // City (Optional)
        _FieldLabel(label: 'City', required: false),
        const SizedBox(height: 6),
        _WaitlistTextField(
          key: const Key('waitlist-city'),
          controller: _cityController,
          hintText: 'e.g. Bengaluru, Mumbai, Delhi',
          keyboardType: TextInputType.streetAddress,
          autofillHints: const [AutofillHints.addressCity],
          textInputAction: TextInputAction.done,
          isInvalid: _cityInvalid,
          enabled: !_isSubmitting,
          onChanged: (_) => _clearFieldError(city: true),
          onSubmitted: (_) => _handleSubmit(),
        ),
        const SizedBox(height: 16),

        // Willingness to Pay for Extra Features (Optional)
        _WillingnessToPayField(
          selectedOption: _willingToPay,
          enabled: !_isSubmitting,
          onSelected: (option) {
            setState(() {
              _willingToPay = _willingToPay == option ? null : option;
            });
          },
        ),
        const SizedBox(height: 16),

        // Promotional WhatsApp/SMS Consent (Unchecked by default)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: InkWell(
            key: const Key('waitlist-consent-row'),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            onTap: _isSubmitting
                ? null
                : () => setState(() => _promoConsent = !_promoConsent),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    key: const Key('waitlist-promo-consent'),
                    value: _promoConsent,
                    onChanged: _isSubmitting
                        ? null
                        : (val) =>
                            setState(() => _promoConsent = val ?? false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'I agree to receive promotional WhatsApp and SMS updates from ASTROMETT.',
                    style: AppTypography.labelLg(
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ).copyWith(height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Error Banner
        if (_errorMessage != null) ...[
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Container(
              key: const Key('waitlist-error'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.errorContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                _errorMessage!,
                style: AppTypography.labelLg(color: AppColors.error),
              ),
            ),
          ),
        ],

        const SizedBox(height: 18),

        PrimaryPillButton(
          key: const Key('waitlist-submit'),
          label: _isSubmitting ? 'Joining Waitlist...' : 'Join the Waitlist',
          expand: true,
          isLoading: _isSubmitting,
          onPressed: _isSubmitting ? null : _handleSubmit,
        ),

        if (_service.isMock) ...[
          const SizedBox(height: 10),
          Text(
            'Mock Mode (Phase 2): Validated and handled by MockWaitlistRepository (no database connected).',
            textAlign: TextAlign.center,
            style: AppTypography.labelSm(
              color: AppColors.outline,
            ).copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ],
    );
  }

  Widget _buildAgeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: 'Age', required: true),
        const SizedBox(height: 6),
        _WaitlistTextField(
          key: const Key('waitlist-age'),
          controller: _ageController,
          focusNode: _ageFocusNode,
          hintText: 'Enter your age',
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          textInputAction: TextInputAction.next,
          isInvalid: _ageInvalid,
          enabled: !_isSubmitting,
          onChanged: (_) => _clearFieldError(age: true),
        ),
      ],
    );
  }

  Widget _buildGenderField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: 'Gender', required: false),
        const SizedBox(height: 6),
        _GenderDropdown(
          key: const Key('waitlist-gender'),
          value: _selectedGender,
          enabled: !_isSubmitting,
          onChanged: (value) => setState(() => _selectedGender = value),
        ),
      ],
    );
  }

  Widget _buildSuccessState() {
    return Semantics(
      liveRegion: true,
      child: Padding(
        key: const Key('waitlist-success'),
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "You're on the list! ✨",
              textAlign: TextAlign.center,
              style: AppTypography.headlineTitleLg(color: AppColors.onSurface),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                "Welcome to the ASTROMETT founding community. We'll notify you when we launch.",
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
              ),
            ),
            if (_lastIsMockSubmission) ...[
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Column(
                  children: [
                    Text(
                      'Temporary Mock Submission (Phase 2)',
                      style: AppTypography.labelSm(color: AppColors.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _lastSubmittedRegistration != null
                          ? 'Validated ${_lastSubmittedRegistration!.fullName} (${_lastSubmittedRegistration!.email}). Stored in temporary mock memory only — not saved to a real database.'
                          : 'Form validated locally. Not saved to a real database.',
                      textAlign: TextAlign.center,
                      style: AppTypography.labelSm(
                        color: AppColors.onSurfaceVariant,
                      ).copyWith(fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextButton(
                key: const Key('waitlist-reset'),
                onPressed: _resetForm,
                child: Text(
                  'Reset mock form',
                  style: AppTypography.labelLg(color: AppColors.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.required});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        style: AppTypography.labelLg(color: AppColors.onSurface),
        children: required
            ? [
                TextSpan(
                  text: ' *',
                  style: AppTypography.labelLg(color: AppColors.secondary),
                ),
              ]
            : const [],
      ),
    );
  }
}

class _WaitlistTextField extends StatelessWidget {
  const _WaitlistTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.focusNode,
    this.keyboardType,
    this.autofillHints,
    this.inputFormatters,
    this.textInputAction,
    this.isInvalid = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final bool isInvalid;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        isInvalid ? AppColors.error : AppColors.outlineVariant;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        keyboardType: keyboardType,
        autofillHints: autofillHints,
        inputFormatters: inputFormatters,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: AppTypography.bodyMd(color: AppColors.onSurface),
        decoration: InputDecoration(
          hintText: hintText,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            borderSide: BorderSide(color: borderColor),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            borderSide: BorderSide(
              color: AppColors.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            borderSide: BorderSide(
              color: isInvalid ? AppColors.error : AppColors.primary,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _CountryCodeDropdown extends StatelessWidget {
  const _CountryCodeDropdown({
    super.key,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String value;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surfaceContainerLowest,
          style: AppTypography.bodyMd(color: AppColors.onSurface),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: AppColors.onSurfaceVariant,
          ),
          onChanged: enabled ? onChanged : null,
          items: WaitlistValidator.countryCodes
              .map(
                (option) => DropdownMenuItem<String>(
                  value: option.dialCode,
                  child: Text(
                    option.label,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMd(color: AppColors.onSurface),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _GenderDropdown extends StatelessWidget {
  const _GenderDropdown({
    super.key,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String? value;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surfaceContainerLowest,
          hint: Text(
            'Select gender',
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMd(color: AppColors.onSurface),
          ),
          style: AppTypography.bodyMd(color: AppColors.onSurface),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: AppColors.onSurfaceVariant,
          ),
          onChanged: enabled ? onChanged : null,
          items: [
            DropdownMenuItem<String>(
              value: null,
              child: Text(
                'Select gender',
                style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
              ),
            ),
            ...WaitlistValidator.genderOptions.map(
              (option) => DropdownMenuItem<String>(
                value: option,
                child: Text(
                  option,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMd(color: AppColors.onSurface),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WillingnessToPayField extends StatelessWidget {
  const _WillingnessToPayField({
    required this.selectedOption,
    required this.enabled,
    required this.onSelected,
  });

  final String? selectedOption;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Would you be willing to pay an additional fee to access premium features on Astromett?',
          style: AppTypography.labelLg(color: AppColors.onSurface),
        ),
        const SizedBox(height: 4),
        Text(
          'Some advanced features may be available through optional paid plans. Your feedback will help us understand user preferences.',
          style: AppTypography.labelSm(
            color: AppColors.onSurfaceVariant,
          ).copyWith(fontWeight: FontWeight.w400, height: 1.4),
        ),
        const SizedBox(height: 10),
        Column(
          children: [
            for (var i = 0;
                i < WaitlistValidator.willingToPayOptions.length;
                i++) ...[
              _WillingnessOptionCard(
                key: Key('willing-to-pay-option-$i'),
                label: WaitlistValidator.willingToPayOptions[i],
                isSelected:
                    selectedOption == WaitlistValidator.willingToPayOptions[i],
                enabled: enabled,
                onTap: () =>
                    onSelected(WaitlistValidator.willingToPayOptions[i]),
              ),
              if (i < WaitlistValidator.willingToPayOptions.length - 1)
                const SizedBox(height: 8),
            ],
          ],
        ),
      ],
    );
  }
}

class _WillingnessOptionCard extends StatefulWidget {
  const _WillingnessOptionCard({
    super.key,
    required this.label,
    required this.isSelected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_WillingnessOptionCard> createState() => _WillingnessOptionCardState();
}

class _WillingnessOptionCardState extends State<_WillingnessOptionCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isSelected
        ? AppColors.lavenderMist.withValues(alpha: 0.45)
        : (_isHovered && widget.enabled)
            ? AppColors.surfaceContainerLow
            : AppColors.surfaceContainerLowest;
    final borderColor =
        widget.isSelected ? AppColors.primary : AppColors.outlineVariant;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: widget.isSelected,
      enabled: widget.enabled,
      label: widget.label,
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: AppSpacing.stateChangeDuration,
            curve: Curves.easeOut,
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: borderColor,
                width: widget.isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: AppSpacing.stateChangeDuration,
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.isSelected
                        ? AppColors.primary
                        : AppColors.surfaceContainerLowest,
                    border: Border.all(
                      color: widget.isSelected
                          ? AppColors.primary
                          : AppColors.outline,
                      width: 1.5,
                    ),
                  ),
                  child: widget.isSelected
                      ? Center(
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.onPrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.label,
                    style: AppTypography.bodyMd(
                      color: widget.isSelected
                          ? AppColors.deepPurple
                          : AppColors.onSurface,
                      fontWeight:
                          widget.isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
