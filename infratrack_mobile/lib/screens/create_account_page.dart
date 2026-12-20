part of '../main.dart';

const createAccountRouteName = 'create-account';
const accountAlreadyExistsErrorCode = 'ACCOUNT_ALREADY_EXISTS';

typedef RegistrationConflictCallback = void Function(String message);

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  MatiCityBarangay _selectedBarangay = const MatiCityBarangay(
    label: 'Central',
    value: 'Barangay Central',
  );
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isCheckingRegistration = false;
  String? _registrationError;

  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_passwordController.text);
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_passwordController.text);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  String? _emailValidator(String? value) {
    final required = _required(value, 'Email address');
    if (required != null) return required;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _mobileValidator(String? value) {
    final required = _required(value, 'Mobile number');
    if (required != null) return required;
    if (!RegExp(r'^\d{11}$').hasMatch(value!.trim())) {
      return 'Mobile number must contain exactly 11 digits.';
    }
    return null;
  }

  Future<void> _continue() async {
    if (_isCheckingRegistration || !_formKey.currentState!.validate()) return;
    setState(() {
      _isCheckingRegistration = true;
      _registrationError = null;
    });
    try {
      await ApiService.checkRegistrationAvailability(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        mobile: _mobileController.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VerifyIdPage(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            mobile: _mobileController.text.trim(),
            barangay: _selectedBarangay.value,
            password: _passwordController.text,
            onRegistrationConflict: _showRegistrationConflict,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _registrationError = error.message);
    } finally {
      if (mounted) {
        setState(() => _isCheckingRegistration = false);
      }
    }
  }

  void _showRegistrationConflict(String message) {
    if (!mounted) return;
    setState(() => _registrationError = message);
    Navigator.of(context).popUntil(
      (route) => route.settings.name == createAccountRouteName || route.isFirst,
    );
  }

  void _clearRegistrationError() {
    if (_registrationError != null) {
      setState(() => _registrationError = null);
    }
  }

  Future<void> _selectBarangay() async {
    final selectedBarangay = await showModalBottomSheet<MatiCityBarangay>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _BarangayPickerSheet(selectedBarangay: _selectedBarangay),
    );
    if (!mounted || selectedBarangay == null) return;
    setState(() => _selectedBarangay = selectedBarangay);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? infraDarkBackground : const Color(0xFFEAF4F0),
      appBar: AppBar(
        backgroundColor: (dark ? infraDarkSurface : Colors.white).withValues(
          alpha: .36,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back, color: dark ? infraDarkText : navy),
        ),
      ),
      body: Stack(
        children: [
          const Positioned(
            top: -90,
            right: -70,
            child: _GlassOrb(size: 230, color: Color(0x331B8A83)),
          ),
          const Positioned(
            top: 210,
            left: -115,
            child: _GlassOrb(size: 210, color: Color(0x22C1592B)),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: dark
                      ? [infraDarkBackground, infraDarkSurface]
                      : [const Color(0xFFEAF4F0), sand.withValues(alpha: .82)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                top: false,
                child: Form(
                  key: _formKey,
                  child: AppScroll(
                    paddingTop: 10,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: BackdropFilter(
                            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                20,
                                18,
                                18,
                              ),
                              decoration: BoxDecoration(
                                color: dark
                                    ? infraDarkSurface
                                    : Colors.white.withValues(alpha: .52),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: dark
                                      ? infraDarkBorder
                                      : Colors.white.withValues(alpha: .78),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (dark ? Colors.black : navy)
                                        .withValues(alpha: dark ? .36 : .10),
                                    blurRadius: 26,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const _SignupProgress(),
                                  const SizedBox(height: 18),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: dark
                                          ? infraDarkControl
                                          : navy.withValues(alpha: .06),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: dark
                                            ? infraDarkBorder
                                            : navy.withValues(alpha: .10),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _SignupIntroIcon(),
                                        SizedBox(width: 11),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Join the verified citizen network',
                                                style: TextStyle(
                                                  color: dark
                                                      ? infraDarkText
                                                      : navy,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              SizedBox(height: 5),
                                              Text(
                                                'Create an account to file reports, follow progress, and help improve Mati City.',
                                                style: TextStyle(
                                                  color: dark
                                                      ? infraDarkMutedText
                                                      : inkSoft,
                                                  fontSize: 11,
                                                  height: 1.45,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'Create your citizen account',
                                    style: infraHeading(
                                      color: dark ? infraDarkText : navy,
                                      fontSize: 22,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Every account is verified with a valid ID and a live selfie so reports stay trustworthy and duplicate or fake accounts are filtered out.',
                                    style: TextStyle(
                                      color: dark
                                          ? infraDarkMutedText
                                          : inkSoft,
                                      fontSize: 12.5,
                                      height: 1.5,
                                    ),
                                  ),
                                  if (_registrationError != null) ...[
                                    const SizedBox(height: 14),
                                    Container(
                                      key: const ValueKey(
                                        'registration-account-error',
                                      ),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.errorContainer,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.error_outline_rounded,
                                            color: theme
                                                .colorScheme
                                                .onErrorContainer,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              _registrationError!,
                                              style: TextStyle(
                                                color: theme
                                                    .colorScheme
                                                    .onErrorContainer,
                                                fontSize: 12,
                                                height: 1.4,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 22),
                                  _SignupField(
                                    label: AppLocalizations.of(context)
                                        .fullLegalName,
                                    hint: AppLocalizations.of(context).nameHint,
                                    icon: Icons.badge_outlined,
                                    controller: _nameController,
                                    validator: (value) =>
                                        _required(value, 'Full legal name'),
                                    onChanged: (_) => _clearRegistrationError(),
                                  ),
                                  _SignupGroupHeading(
                                    title: AppLocalizations.of(context)
                                        .accountDetails,
                                    subtitle: AppLocalizations.of(context)
                                        .contactDetailsSubtitle,
                                  ),
                                  _SignupField(
                                    label: AppLocalizations.of(context)
                                        .emailAddress,
                                    hint: 'you@example.com',
                                    icon: Icons.mail_outline,
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: _emailValidator,
                                    onChanged: (_) => _clearRegistrationError(),
                                  ),
                                  _SignupField(
                                    label: AppLocalizations.of(context)
                                        .mobileNumber,
                                    hint: '09XXXXXXXXX',
                                    icon: Icons.call_outlined,
                                    controller: _mobileController,
                                    keyboardType: TextInputType.phone,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(11),
                                    ],
                                    validator: _mobileValidator,
                                    onChanged: (_) => _clearRegistrationError(),
                                  ),
                                  const _SignupLabel('Barangay'),
                                  InkWell(
                                    key: const ValueKey(
                                      'barangay-picker-field',
                                    ),
                                    onTap: _selectBarangay,
                                    borderRadius: BorderRadius.circular(14),
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: dark
                                            ? infraDarkControl
                                            : Colors.white.withValues(
                                                alpha: .78,
                                              ),
                                        prefixIcon: Icon(
                                          Icons.place_outlined,
                                          color: dark
                                              ? infraDarkMutedText
                                              : inkSoft,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _selectedBarangay.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: dark
                                                ? infraDarkMutedText
                                                : inkSoft,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _SignupGroupHeading(
                                    title: AppLocalizations.of(context)
                                        .secureAccount,
                                    subtitle: AppLocalizations.of(context)
                                        .createPasswordSubtitle,
                                  ),
                                  _SignupField(
                                    label: AppLocalizations.of(context)
                                        .passwordLabel,
                                    hint: AppLocalizations.of(context)
                                        .passwordHint,
                                    icon: Icons.key_outlined,
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    validator: (value) {
                                      final required = _required(
                                        value,
                                        'Password',
                                      );
                                      if (required != null) return required;
                                      if (value!.length < 8) {
                                        return 'Password must be at least 8 characters.';
                                      }
                                      if (!_hasUppercase) {
                                        return 'Password needs at least 1 uppercase letter.';
                                      }
                                      if (!_hasNumber) {
                                        return 'Password needs at least 1 number.';
                                      }
                                      return null;
                                    },
                                    onChanged: (_) => setState(() {}),
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                  _PasswordRequirements(
                                    hasLength:
                                        _passwordController.text.length >= 8,
                                    hasUppercase: _hasUppercase,
                                    hasNumber: _hasNumber,
                                  ),
                                  _SignupField(
                                    label: AppLocalizations.of(context)
                                        .confirmPassword,
                                    hint: AppLocalizations.of(context)
                                        .repeatPasswordHint,
                                    icon: Icons.key_outlined,
                                    controller: _confirmController,
                                    obscureText: _obscureConfirm,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please confirm your password.';
                                      }
                                      if (value != _passwordController.text) {
                                        return 'Your confirmation doesn’t match the Password above.';
                                      }
                                      return null;
                                    },
                                    onChanged: (_) => setState(() {}),
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(
                                        () =>
                                            _obscureConfirm = !_obscureConfirm,
                                      ),
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                  if (_confirmController.text.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          _confirmController.text ==
                                                  _passwordController.text
                                              ? Icons.check_circle_outline
                                              : Icons.error_outline,
                                          size: 16,
                                          color:
                                              _confirmController.text ==
                                                  _passwordController.text
                                              ? (dark ? infraDarkAccent : green)
                                              : red,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          _confirmController.text ==
                                                  _passwordController.text
                                              ? AppLocalizations.of(context)
                                                    .passwordsMatch
                                              : AppLocalizations.of(context)
                                                    .passwordsDoNotMatch,
                                          style: TextStyle(
                                            color:
                                                _confirmController.text ==
                                                    _passwordController.text
                                                ? (dark
                                                      ? infraDarkAccent
                                                      : green)
                                                : red,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: (dark ? infraDarkAccent : teal)
                                          .withValues(alpha: .10),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.verified_user_outlined,
                                          color: dark ? infraDarkAccent : teal,
                                          size: 20,
                                        ),
                                        SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            'Your account will be verified with a valid government ID and a live selfie. Your documents are never shown publicly.',
                                            style: TextStyle(
                                              color: dark
                                                  ? infraDarkText
                                                  : const Color(0xFF0E4F49),
                                              fontSize: 11.5,
                                              height: 1.45,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 54,
                                    child: FilledButton(
                                      onPressed: _isCheckingRegistration
                                          ? null
                                          : _continue,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: clay,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                      child: _isCheckingRegistration
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Text(
                                              'Continue to ID verification',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Center(
                                    child: TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      child: Text.rich(
                                        TextSpan(
                                          text: 'Already verified? ',
                                          style: TextStyle(
                                            color: dark
                                                ? infraDarkMutedText
                                                : inkSoft,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: 'Log in',
                                              style: TextStyle(
                                                color: dark
                                                    ? infraDarkAccent
                                                    : teal,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarangayPickerSheet extends StatefulWidget {
  const _BarangayPickerSheet({required this.selectedBarangay});

  final MatiCityBarangay selectedBarangay;

  @override
  State<_BarangayPickerSheet> createState() => _BarangayPickerSheetState();
}

class _BarangayPickerSheetState extends State<_BarangayPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final maxHeight = math.min(
      (mediaQuery.size.height - mediaQuery.viewInsets.bottom) * .74,
      620.0,
    );
    final results = filterMatiCityBarangays(_query);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: Material(
        key: const ValueKey('barangay-picker-panel'),
        color: dark ? infraDarkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dark ? infraDarkBorder : line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 17),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Select barangay',
                        style: TextStyle(
                          color: dark ? infraDarkText : navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: dark ? infraDarkMutedText : inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('barangay-search'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).searchBarangays,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: dark ? infraDarkMutedText : inkSoft,
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: dark
                        ? infraDarkControl
                        : sand.withValues(alpha: .55),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: results.isEmpty
                      ? Center(
                          child: Text(
                            'No barangays found',
                            style: TextStyle(
                              color: dark ? infraDarkMutedText : inkSoft,
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: results.length,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            color: dark ? infraDarkBorder : line,
                          ),
                          itemBuilder: (context, index) {
                            final barangay = results[index];
                            final selected =
                                barangay.label == widget.selectedBarangay.label;
                            return ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              title: Text(
                                barangay.label,
                                style: TextStyle(
                                  color: dark ? infraDarkText : navy,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              trailing: selected
                                  ? Icon(
                                      Icons.check_circle_rounded,
                                      color: dark ? infraDarkAccent : teal,
                                    )
                                  : null,
                              onTap: () => Navigator.of(context).pop(barangay),
                            );
                          },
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

class VerifyIdPage extends StatefulWidget {
  const VerifyIdPage({
    super.key,
    this.name,
    this.email,
    this.mobile,
    this.barangay,
    this.password,
    this.onRegistrationConflict,
  });

  final String? name;
  final String? email;
  final String? mobile;
  final String? barangay;
  final String? password;
  final RegistrationConflictCallback? onRegistrationConflict;

  @override
  State<VerifyIdPage> createState() => _VerifyIdPageState();
}

class _VerifyIdPageState extends State<VerifyIdPage> {
  final _picker = ImagePicker();
  final _idTypes = const [
    ('National ID', Icons.badge_outlined),
    ("Driver's License", Icons.directions_car_outlined),
    ("Voter's ID", Icons.how_to_vote_outlined),
    ('Passport', Icons.flight_outlined),
    ('UMID / SSS', Icons.school_outlined),
  ];
  int _selectedId = 0;
  XFile? _frontImage;
  XFile? _backImage;
  bool _isProcessing = false;

  Future<void> _pickImage({required bool front}) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final dark = theme.brightness == Brightness.dark;
        final titleColor = dark ? theme.colorScheme.onSurface : navy;
        final subtitleColor = dark
            ? theme.colorScheme.onSurfaceVariant
            : inkSoft;
        final tileColor = dark
            ? infraDarkControl
            : Colors.white.withValues(alpha: .68);

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          decoration: BoxDecoration(
            color: dark ? infraDarkSurface : sand,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dark ? infraDarkBorder : line,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Add ${front ? 'front' : 'back'} of ID',
                  style: infraHeading(
                    color: titleColor,
                    fontSize: 18,
                    weight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Choose how you want to add your ID photo.',
                  style: TextStyle(color: subtitleColor, fontSize: 12),
                ),
                const SizedBox(height: 12),
                Material(
                  color: tileColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: teal,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.camera_alt_outlined),
                    ),
                    title: Text(
                      'Take a photo',
                      style: TextStyle(
                        color: titleColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Use your phone camera',
                      style: TextStyle(color: subtitleColor),
                    ),
                    onTap: () =>
                        Navigator.of(sheetContext).pop(ImageSource.camera),
                  ),
                ),
                const SizedBox(height: 8),
                Material(
                  color: tileColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: clay,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.photo_library_outlined),
                    ),
                    title: Text(
                      'Choose from gallery',
                      style: TextStyle(
                        color: titleColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Select an existing clear photo',
                      style: TextStyle(color: subtitleColor),
                    ),
                    onTap: () =>
                        Navigator.of(sheetContext).pop(ImageSource.gallery),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (source == null) return;

    try {
      final image = await _picker.pickImage(source: source, imageQuality: 85);
      if (image == null || !mounted) return;
      setState(() {
        if (front) {
          _frontImage = image;
        } else {
          _backImage = image;
        }
      });
    } on PlatformException {
      if (!mounted) return;
      showInfraNotice(
        context,
        'Unable to access images. Please check app permissions.',
        kind: InfraNoticeKind.warning,
      );
    }
  }

  Future<void> _continue() async {
    if (_frontImage == null) {
      showInfraNotice(
        context,
        'Please upload the front side of your ID first.',
        kind: InfraNoticeKind.warning,
      );
      return;
    }
    if (_backImage == null) {
      showInfraNotice(
        context,
        'Please upload the back side of your ID.',
        kind: InfraNoticeKind.warning,
      );
      return;
    }

    setState(() => _isProcessing = true);
    if (!mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SelfieVerificationPage(
          idImage: _frontImage!,
          idBackImage: _backImage!,
          documentType: _idTypes[_selectedId].$1,
          idFace: null,
          name: widget.name,
          email: widget.email,
          mobile: widget.mobile,
          barangay: widget.barangay,
          password: widget.password,
          onRegistrationConflict: widget.onRegistrationConflict,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? infraDarkBackground : const Color(0xFFEAF4F0),
      appBar: AppBar(
        backgroundColor: (dark ? infraDarkSurface : Colors.white).withValues(
          alpha: .36,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back, color: dark ? infraDarkText : navy),
        ),
      ),
      body: Stack(
        children: [
          const Positioned(
            top: -90,
            right: -70,
            child: _GlassOrb(size: 230, color: Color(0x331B8A83)),
          ),
          const Positioned(
            top: 290,
            left: -120,
            child: _GlassOrb(size: 210, color: Color(0x22C1592B)),
          ),
          SafeArea(
            top: false,
            child: AppScroll(
              paddingTop: 10,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                        decoration: BoxDecoration(
                          color: dark
                              ? infraDarkSurface
                              : Colors.white.withValues(alpha: .76),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: dark
                                ? infraDarkBorder
                                : Colors.white.withValues(alpha: .9),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (dark ? Colors.black : navy).withValues(
                                alpha: dark ? .36 : .10,
                              ),
                              blurRadius: 26,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _SignupProgress(activeStep: 2),
                            const SizedBox(height: 20),
                            const _StepIcon(
                              icon: Icons.badge_outlined,
                              color: clay,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Verify a government ID',
                              style: infraHeading(
                                color: dark
                                    ? theme.colorScheme.onSurface
                                    : navy,
                                fontSize: 22,
                                weight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "This confirms you're a real resident before you can file reports.",
                              style: TextStyle(
                                color: dark
                                    ? theme.colorScheme.onSurfaceVariant
                                    : inkSoft,
                                fontSize: 12.5,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const _VerificationNote(),
                            const SizedBox(height: 20),
                            const _SignupLabel('Select ID type'),
                            SizedBox(
                              height: 48,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _idTypes.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final item = _idTypes[index];
                                  final selected = index == _selectedId;
                                  return ChoiceChip(
                                    label: Text(item.$1),
                                    avatar: Icon(item.$2, size: 16),
                                    selected: selected,
                                    onSelected: (_) =>
                                        setState(() => _selectedId = index),
                                    selectedColor: theme.colorScheme.primary,
                                    backgroundColor: dark
                                        ? infraDarkControl
                                        : Colors.white.withValues(alpha: .64),
                                    labelStyle: TextStyle(
                                      color: selected
                                          ? theme.colorScheme.onPrimary
                                          : dark
                                          ? theme.colorScheme.onSurface
                                          : inkSoft,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    side: BorderSide(
                                      color: selected
                                          ? theme.colorScheme.primary
                                          : dark
                                          ? infraDarkBorder
                                          : line,
                                    ),
                                    avatarBorder: const CircleBorder(),
                                    showCheckmark: false,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                            const _SignupLabel('Upload photos of your ID'),
                            Row(
                              children: [
                                Expanded(
                                  child: _IdUploadBox(
                                    label: AppLocalizations.of(context).idFront,
                                    sublabel: AppLocalizations.of(context)
                                        .idFrontHint,
                                    image: _frontImage,
                                    onTap: () => _pickImage(front: true),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _IdUploadBox(
                                    label: AppLocalizations.of(context).idBack,
                                    sublabel: AppLocalizations.of(context)
                                        .idBackHint,
                                    image: _backImage,
                                    onTap: () => _pickImage(front: false),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            const _VerificationChecklist(),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: FilledButton.icon(
                                onPressed: _isProcessing ? null : _continue,
                                icon: const Icon(Icons.arrow_forward, size: 19),
                                label: Text(
                                  _isProcessing
                                      ? 'Detecting face…'
                                      : 'Continue to selfie verification',
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: clay,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum LivenessChallenge { turnLeft, turnRight, blink }

class LivenessChallengeState {
  static const double minTurnAngle = 20.0;
  static const double maxTurnAngle = 55.0;

  static String instructionFor(LivenessChallenge challenge) {
    switch (challenge) {
      case LivenessChallenge.turnLeft:
        return 'Slowly turn your head left.';
      case LivenessChallenge.turnRight:
        return 'Slowly turn your head right.';
      case LivenessChallenge.blink:
        return 'Blink once when you are ready.';
    }
  }

  static bool isTurnSatisfied({
    required double headYaw,
    required bool turnLeft,
  }) {
    final magnitude = headYaw.abs();
    if (turnLeft) {
      return headYaw <= -minTurnAngle &&
          headYaw >= -maxTurnAngle &&
          magnitude >= minTurnAngle;
    }
    return headYaw >= minTurnAngle &&
        headYaw <= maxTurnAngle &&
        magnitude >= minTurnAngle;
  }

  static List<LivenessChallenge> randomizedSequence() {
    final sequence = <LivenessChallenge>[
      LivenessChallenge.turnLeft,
      LivenessChallenge.turnRight,
      LivenessChallenge.blink,
    ]..shuffle(math.Random());
    return sequence;
  }
}

class _FaceVerificationService {
  static List<Rect> detectionRegions(double width, double height) {
    final safeWidth = width <= 0 ? 1.0 : width;
    final safeHeight = height <= 0 ? 1.0 : height;

    return [
      Rect.fromLTWH(0, 0, safeWidth, safeHeight),
      Rect.fromLTWH(
        safeWidth * 0.15,
        safeHeight * 0.08,
        safeWidth * 0.7,
        safeHeight * 0.84,
      ),
      Rect.fromLTWH(
        safeWidth * 0.08,
        safeHeight * 0.14,
        safeWidth * 0.84,
        safeHeight * 0.72,
      ),
      Rect.fromLTWH(
        safeWidth * 0.05,
        safeHeight * 0.2,
        safeWidth * 0.9,
        safeHeight * 0.6,
      ),
    ];
  }

  static Future<Uint8List?> _cropImageRegion(
    ui.Image image,
    Rect region,
  ) async {
    final left = region.left.clamp(0, image.width.toDouble()).toDouble();
    final top = region.top.clamp(0, image.height.toDouble()).toDouble();
    final width = region.width
        .clamp(1, (image.width.toDouble() - left).clamp(1, double.infinity))
        .toDouble();
    final height = region.height
        .clamp(1, (image.height.toDouble() - top).clamp(1, double.infinity))
        .toDouble();
    final cropRect = Rect.fromLTWH(left, top, width, height);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImageRect(
      image,
      cropRect,
      Rect.fromLTWH(0, 0, cropRect.width, cropRect.height),
      Paint(),
    );
    final picture = recorder.endRecording();
    final scaled = await picture.toImage(
      cropRect.width.ceil(),
      cropRect.height.ceil(),
    );
    final bytes = await scaled.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  }

  static Future<List<Face>> detect(XFile image) async {
    final path = image.path.trim();
    if (path.isEmpty) {
      return const <Face>[];
    }

    final detector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableLandmarks: false,
        enableContours: false,
        enableClassification: false,
        minFaceSize: 0.05,
      ),
    );

    try {
      final file = File(path);
      final candidatePaths = <String>[path];

      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        if (bytes.isNotEmpty) {
          final codec = await ui.instantiateImageCodec(
            bytes,
            targetWidth: 1800,
          );
          final frame = await codec.getNextFrame();
          final decoded = frame.image;

          for (final region in detectionRegions(
            decoded.width.toDouble(),
            decoded.height.toDouble(),
          )) {
            final cropped = await _cropImageRegion(decoded, region);
            if (cropped == null || cropped.isEmpty) {
              continue;
            }
            final temporaryFile = File(
              '${Directory.systemTemp.path}${Platform.pathSeparator}'
              'infratrack_id_${DateTime.now().microsecondsSinceEpoch}_${candidatePaths.length}.png',
            );
            await temporaryFile.writeAsBytes(cropped, flush: true);
            if (await temporaryFile.exists()) {
              candidatePaths.add(temporaryFile.path);
            }
          }
        }
      }

      for (final candidatePath in candidatePaths) {
        try {
          final faces = await detector.processImage(
            InputImage.fromFilePath(candidatePath),
          );
          if (faces.isNotEmpty) {
            return faces;
          }
        } catch (_) {
          // Try the next candidate if this image path does not decode cleanly.
        }
      }

      return const <Face>[];
    } on Exception {
      return const <Face>[];
    } finally {
      await detector.close();
    }
  }

  // This is only a visual-quality comparison. ML Kit detects faces but does
  // not identify people. A production identity match must use embeddings on a
  // secure backend and never trust this client-side score for approval.
  static double qualitySimilarity(Rect idFace, Rect selfieFace) {
    final idRatio = idFace.width / idFace.height;
    final selfieRatio = selfieFace.width / selfieFace.height;
    final difference = (idRatio - selfieRatio).abs();
    return (1 - difference * 2.5).clamp(0.0, 1.0);
  }
}

class SelfieVerificationPage extends StatefulWidget {
  const SelfieVerificationPage({
    super.key,
    required this.idImage,
    required this.idBackImage,
    this.documentType = 'identity_document',
    this.idFace,
    this.name,
    this.email,
    this.mobile,
    this.barangay,
    this.password,
    this.onRegistrationConflict,
  });

  static const double previewHeight = 620.0;

  final XFile idImage;
  final XFile idBackImage;
  final String documentType;
  final Face? idFace;
  final String? name;
  final String? email;
  final String? mobile;
  final String? barangay;
  final String? password;
  final RegistrationConflictCallback? onRegistrationConflict;

  @override
  State<SelfieVerificationPage> createState() => _SelfieVerificationPageState();
}

class _SelfieVerificationPageState extends State<SelfieVerificationPage> {
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.fast,
      enableContours: false,
      enableLandmarks: false,
      enableClassification: true,
      minFaceSize: 0.02,
    ),
  );

  CameraController? _cameraController;
  XFile? _selfie;
  Uint8List? _selfieReviewBytes;
  String _status = 'Center your face in the frame.';
  double? _score;
  bool _processing = false;
  bool _livenessCheckRunning = false;
  bool _captureInProgress = false;
  bool _livenessComplete = false;
  bool _frameAnalysisInProgress = false;
  int _challengeIndex = -1;
  int _centeredFrames = 0;
  int _turnFrames = 0;
  int _blinkClosedFrames = 0;
  bool _blinkWasOpen = false;
  bool _blinkWasClosed = false;
  List<LivenessChallenge> _challenges = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initCamera();
      }
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException(
          'NoCameraAvailable',
          'No camera was found on this device.',
        );
      }
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();
      try {
        await _cameraController!.setExposureMode(ExposureMode.auto);
        await _cameraController!.setFocusMode(FocusMode.auto);
        await _cameraController!.setExposurePoint(const Offset(.5, .42));
        await _cameraController!.setFocusPoint(const Offset(.5, .42));
      } on CameraException {
        // Some front cameras do not expose manual focus or exposure points.
      }
      if (!mounted) return;

      setState(() {
        _status = 'Center your face in the oval.';
      });
      await _startLivenessCheck();
    } on CameraException catch (error) {
      if (!mounted) return;
      _showMessage(
        'Unable to access the camera: ${error.description ?? error.code}',
      );
    } on MissingPluginException {
      if (!mounted) return;
      _showMessage('Camera support is unavailable in this build.');
    } catch (error) {
      if (!mounted) return;
      _showMessage('Unable to initialize the camera: $error');
    }
  }

  Future<void> _startLivenessCheck() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (_livenessCheckRunning) return;

    _livenessCheckRunning = true;
    try {
      if (!mounted) return;

      setState(() {
        _score = null;
        _selfie = null;
        _selfieReviewBytes = null;
        _processing = false;
        _livenessComplete = false;
        _captureInProgress = false;
        _challenges = const [LivenessChallenge.blink];
        _challengeIndex = -1;
        _centeredFrames = 0;
        _turnFrames = 0;
        _blinkClosedFrames = 0;
        _blinkWasOpen = false;
        _blinkWasClosed = false;
        _status = 'Center your face in the oval.';
      });

      final controller = _cameraController!;
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
      if (!mounted) return;
      await controller.startImageStream((image) {
        unawaited(_processCameraFrame(image));
      });
    } catch (error, stackTrace) {
      debugPrint('Unable to start live selfie detection: $error');
      debugPrintStack(stackTrace: stackTrace);
      _livenessComplete = true;
      if (mounted) {
        setState(() {
          _status = 'Unable to start live selfie detection.';
        });
      }
    } finally {
      _livenessCheckRunning = false;
    }
  }

  InputImage? _inputImageFromCameraFrame(CameraImage image) {
    final controller = _cameraController;
    if (controller == null || image.planes.length != 1) return null;

    final camera = controller.description;
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      const orientations = {
        DeviceOrientation.portraitUp: 0,
        DeviceOrientation.landscapeLeft: 90,
        DeviceOrientation.portraitDown: 180,
        DeviceOrientation.landscapeRight: 270,
      };
      var compensation = orientations[controller.value.deviceOrientation];
      if (compensation == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        compensation = (sensorOrientation + compensation) % 360;
      } else {
        compensation = (sensorOrientation - compensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(compensation);
    }

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (rotation == null ||
        format == null ||
        (Platform.isAndroid && format != InputImageFormat.nv21) ||
        (Platform.isIOS && format != InputImageFormat.bgra8888)) {
      return null;
    }

    final plane = image.planes.single;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  Future<void> _processCameraFrame(CameraImage image) async {
    if (_frameAnalysisInProgress || _livenessComplete || _processing) return;
    _frameAnalysisInProgress = true;

    try {
      final inputImage = _inputImageFromCameraFrame(image);
      if (inputImage == null) {
        throw StateError('Unsupported camera frame format or orientation.');
      }
      final faces = await _faceDetector.processImage(inputImage);
      if (!mounted || _livenessComplete) return;

      if (faces.length != 1) {
        _centeredFrames = 0;
        _turnFrames = 0;
        _setStatus(
          faces.isEmpty
              ? 'Place your face inside the oval.'
              : 'Only one person should be visible.',
        );
        return;
      }

      final face = faces.single;
      if (_challengeIndex == -1) {
        _centeredFrames++;
        if (_centeredFrames >= 2) {
          _challengeIndex = 0;
          _setStatus('Face detected. Blink once when you are ready.');
        } else {
          _setStatus('Face detected. Hold still…');
        }
        return;
      }

      final challenge = _challenges[_challengeIndex];
      final completed = switch (challenge) {
        LivenessChallenge.turnLeft => _turnSatisfied(
          face.headEulerAngleY,
          turnLeft: true,
        ),
        LivenessChallenge.turnRight => _turnSatisfied(
          face.headEulerAngleY,
          turnLeft: false,
        ),
        LivenessChallenge.blink => _blinkSatisfied(face),
      };
      if (!completed) {
        _setStatus(LivenessChallengeState.instructionFor(challenge));
        return;
      }

      if (_challengeIndex + 1 < _challenges.length) {
        _challengeIndex++;
        _turnFrames = 0;
        _blinkClosedFrames = 0;
        _blinkWasOpen = false;
        _blinkWasClosed = false;
        _setStatus(
          LivenessChallengeState.instructionFor(_challenges[_challengeIndex]),
        );
        return;
      }

      _livenessComplete = true;
      _setStatus('Great. Capturing your selfie…');
      final controller = _cameraController;
      if (controller != null && controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
      await _captureSelfie();
    } catch (error, stackTrace) {
      debugPrint('Live camera frame analysis failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _livenessComplete = true;
      if (mounted) {
        setState(() {
          _status =
              'Unable to analyze selfie. Please try again in good lighting.';
        });
      }
      final controller = _cameraController;
      if (controller != null && controller.value.isStreamingImages) {
        try {
          await controller.stopImageStream();
        } on CameraException catch (stopError) {
          debugPrint('Unable to stop camera frame stream: $stopError');
        }
      }
    } finally {
      _frameAnalysisInProgress = false;
    }
  }

  bool _turnSatisfied(double? yaw, {required bool turnLeft}) {
    if (yaw == null) {
      _turnFrames = 0;
      return false;
    }
    if (LivenessChallengeState.isTurnSatisfied(
      headYaw: yaw,
      turnLeft: turnLeft,
    )) {
      _turnFrames++;
    } else {
      _turnFrames = 0;
    }
    return _turnFrames >= 2;
  }

  bool _blinkSatisfied(Face face) {
    final left = face.leftEyeOpenProbability;
    final right = face.rightEyeOpenProbability;
    if (left == null || right == null) return false;

    // Require the complete open -> closed -> open transition. The thresholds
    // are intentionally tolerant because ML Kit probabilities fluctuate with
    // lighting, glasses, and motion blur on front cameras.
    final eyesOpen = left > .55 && right > .55;
    final eyesClosed = left < .45 && right < .45;
    if (eyesOpen && !_blinkWasClosed) {
      _blinkWasOpen = true;
    } else if (_blinkWasOpen && eyesClosed) {
      _blinkClosedFrames++;
      _blinkWasClosed = true;
    }
    return _blinkWasOpen &&
        _blinkWasClosed &&
        eyesOpen &&
        _blinkClosedFrames >= 1;
  }

  void _setStatus(String status) {
    if (mounted && _status != status) {
      setState(() => _status = status);
    }
  }

  Future<void> _showAccountCreatedDialog({
    Map<String, dynamic>? emailNotification,
  }) async {
    final navigator = Navigator.of(context);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Account created',
      barrierColor: deepNavy.withValues(alpha: .34),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (dialogContext, animation, secondaryAnimation) => Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: ColoredBox(color: deepNavy.withValues(alpha: .20)),
            ),
          ),
          Center(
            child: AccountCreatedDialog(
              emailNotification: emailNotification,
              onOk: () {
                navigator.pop();
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute<void>(builder: (_) => const LoginPage()),
                  (_) => false,
                );
              },
            ),
          ),
        ],
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: ScaleTransition(
              scale: Tween<double>(begin: .92, end: 1).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
              ),
              child: child,
            ),
          ),
    );
  }

  Future<void> _captureSelfie({XFile? capturedImage}) async {
    if (_captureInProgress) return;
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      _showMessage('Camera is not ready yet. Please wait a moment.');
      return;
    }

    _captureInProgress = true;
    var failureStage = 'selfie verification';
    Map<String, dynamic>? welcomeEmailNotification;
    try {
      setState(() {
        _processing = true;
        _score = null;
        _status = 'Taking your selfie…';
      });

      final image = capturedImage ?? await _cameraController!.takePicture();
      final mirroredBytes = await mirrorImageHorizontally(
        await image.readAsBytes(),
      );
      if (!mounted) return;
      setState(() {
        _selfie = image;
        _selfieReviewBytes = mirroredBytes;
      });

      final faces = await _FaceVerificationService.detect(image);
      if (!mounted) return;
      if (faces.length != 1) {
        setState(() {
          _processing = false;
          _status = faces.isEmpty
              ? 'No face detected. Retake the selfie in good lighting.'
              : 'Multiple faces detected. Only you should be in the selfie.';
        });
        return;
      }

      final score = widget.idFace == null
          ? null
          : _FaceVerificationService.qualitySimilarity(
              widget.idFace!.boundingBox,
              faces.single.boundingBox,
            );

      setState(() {
        _score = score;
        _status = 'Face detected. Creating your account securely…';
      });
      final isReverification = widget.name == null && ApiService.isSignedIn;
      if (widget.name != null &&
          widget.email != null &&
          widget.mobile != null &&
          widget.barangay != null &&
          widget.password != null) {
        final currentEmail = ApiService.currentUser?['email']
            ?.toString()
            .toLowerCase();
        final accountAlreadyCreated =
            ApiService.isSignedIn &&
            currentEmail == widget.email!.toLowerCase();
        if (!accountAlreadyCreated) {
          failureStage = 'account creation';
          await ApiService.register(
            name: widget.name!,
            email: widget.email!,
            mobile: widget.mobile!,
            barangay: widget.barangay!,
            password: widget.password!,
          );
          welcomeEmailNotification =
              ApiService.lastAccountCreatedEmailNotification;
          await biometricSignIn.disableIfAccountMismatch(widget.email!);
        }
      }
      if (!ApiService.isSignedIn) {
        throw StateError('Sign in before submitting verification documents.');
      }
      if (!mounted) return;
      failureStage = 'verification document upload';
      setState(
        () => _status = isReverification
            ? 'Submitting your updated verification securely…'
            : 'Account created. Uploading verification securely…',
      );
      await ApiService.submitVerificationDocuments(
        idFrontImage: widget.idImage,
        idBackImage: widget.idBackImage,
        selfieImage: XFile.fromData(mirroredBytes, mimeType: 'image/png'),
        selfieFilename: 'selfie-mirrored.png',
        documentType: widget.documentType,
      );
      if (!mounted) return;
      setState(() {
        _status = score == null
            ? 'Verification submitted. An admin will review your ID and selfie.'
            : 'Verification submitted. Your ID and selfie are ready for admin review.';
      });
      if (isReverification) {
        await _showReverificationSubmittedDialog();
      } else {
        await _showAccountCreatedDialog(
          emailNotification: welcomeEmailNotification,
        );
      }
    } on MissingPluginException {
      _showMessage(
        'Face detection is available in the Android/iOS build. Please reinstall the latest APK.',
      );
    } on PlatformException {
      _showMessage(
        'Face detection was unavailable for this selfie. Please try again in good lighting or continue with manual review.',
      );
    } catch (error, stackTrace) {
      debugPrint('$failureStage failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      final message = error.toString().replaceFirst(
        RegExp(r'^(Exception|Error):\s*'),
        '',
      );
      if (failureStage == 'account creation' &&
          error is ApiException &&
          error.code == accountAlreadyExistsErrorCode &&
          widget.onRegistrationConflict != null) {
        widget.onRegistrationConflict!(message);
        return;
      }
      _setStatus('$failureStage failed. $message');
      _showMessage('$failureStage failed: $message');
    } finally {
      _captureInProgress = false;
      if (mounted) {
        setState(() => _processing = false);
      }
    }
  }

  Future<void> _showReverificationSubmittedDialog() async {
    final navigator = Navigator.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Verification submitted'),
        content: const Text(
          'Your updated ID and selfie were submitted. Your account is pending admin review.',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              navigator.pop();
              navigator.pop();
            },
            child: const Text('Back to verification status'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    showInfraNotice(context, message, kind: InfraNoticeKind.error);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final foreground = theme.colorScheme.onSurface;
    final muted = dark ? infraDarkMutedText : inkSoft;
    final accent = dark ? infraDarkAccent : teal;
    final statusAccent = _score == null
        ? accent
        : dark
        ? const Color(0xFF66D2A5)
        : green;
    final buttonForeground = dark ? deepNavy : Colors.white;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: AppScroll(
        paddingTop: 10,
        paddingHorizontal: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SignupProgress(activeStep: 3),
                      const SizedBox(height: 20),
                      _StepIcon(
                        icon: Icons.face_retouching_natural,
                        color: accent,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Verify with a live selfie',
                        style: infraHeading(
                          color: foreground,
                          fontSize: 22,
                          weight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Look straight at the camera, then blink once. Your selfie will be captured automatically.',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12.5,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _LivenessSteps(
                        activeStep: _selfie != null
                            ? _challenges.length + 1
                            : _challengeIndex + 1,
                        challenges: _challenges,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              key: const ValueKey('selfie-camera-viewport'),
              height: SelfieVerificationPage.previewHeight,
              width: double.infinity,
              decoration: const BoxDecoration(color: Colors.black),
              clipBehavior: Clip.hardEdge,
              child:
                  _selfie == null &&
                      _cameraController != null &&
                      _cameraController!.value.isInitialized
                  ? Stack(
                      children: [
                        Positioned.fill(
                          child: CameraPreview(_cameraController!),
                        ),
                        Positioned(
                          top: 18,
                          left: 18,
                          right: 18,
                          child: Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: .42),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                child: Text(
                                  'Follow the instructions below',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Center(
                          child: Container(
                            width: double.infinity,
                            height: 460,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(220),
                              border: Border.all(
                                color: Colors.white70,
                                width: 4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : _selfie == null
                  ? const _FaceFrame()
                  : _selfieReviewBytes == null
                  ? const Center(child: CircularProgressIndicator())
                  : Image.memory(_selfieReviewBytes!, fit: BoxFit.cover),
            ),
            const SizedBox(height: 14),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: dark
                              ? infraDarkControl
                              : statusAccent.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _score == null
                                  ? Icons.info_outline
                                  : Icons.check_circle_outline,
                              color: statusAccent,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _status,
                                style: TextStyle(
                                  color: foreground,
                                  fontSize: 11.5,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_score != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Prototype geometry score: ${(_score! * 100).round()}% · final identity matching must be completed securely on a backend.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 10.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      if (_selfie != null || _livenessComplete)
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton.icon(
                            onPressed: _processing ? null : _startLivenessCheck,
                            icon: const Icon(Icons.refresh),
                            label: Text(
                              _processing
                                  ? 'Checking face…'
                                  : _selfie == null
                                  ? 'Try liveness again'
                                  : 'Retake selfie',
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: dark ? accent : clay,
                              foregroundColor: buttonForeground,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountCreatedDialog extends StatelessWidget {
  const AccountCreatedDialog({
    required this.onOk,
    this.emailNotification,
    super.key,
  });

  final VoidCallback onOk;
  final Map<String, dynamic>? emailNotification;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
        decoration: BoxDecoration(
          color: sand,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withValues(alpha: .82)),
          boxShadow: [
            BoxShadow(
              color: deepNavy.withValues(alpha: .24),
              blurRadius: 36,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icons/account_ready_check.png',
              key: const ValueKey('account-created-success-icon'),
              width: 112,
              height: 116,
              fit: BoxFit.contain,
              semanticLabel: 'Account created successfully',
            ),
            const SizedBox(height: 20),
            DecoratedBox(
              decoration: BoxDecoration(
                color: teal.withValues(alpha: .11),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                child: Text(
                  'VERIFICATION SUBMITTED',
                  style: TextStyle(
                    color: teal,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.05,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Your account is ready!',
              textAlign: TextAlign.center,
              style: infraHeading(
                color: navy,
                fontSize: 23,
                weight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Your account has been created and your ID and selfie have been sent for review. You can now sign in to InfraTrack.',
              textAlign: TextAlign.center,
              style: TextStyle(color: inkSoft, fontSize: 13, height: 1.55),
            ),
            if (emailNotification != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: emailNotification?['sent'] == true
                      ? green.withValues(alpha: .10)
                      : clay.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      emailNotification?['sent'] == true
                          ? Icons.mark_email_read_outlined
                          : Icons.mark_email_unread_outlined,
                      color: emailNotification?['sent'] == true ? green : clay,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        emailNotification?['sent'] == true
                            ? 'A welcome email was sent.'
                            : emailNotification?['configured'] == true
                            ? 'Your account was created, but the welcome email could not be sent. Please contact support.'
                            : 'Your account was created, but email notifications are not configured.',
                        style: const TextStyle(
                          color: ink,
                          fontSize: 11.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .72),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: navy.withValues(alpha: .07)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_user_outlined, color: teal, size: 21),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Our team will review your verification documents. We will keep them private and secure.',
                      style: TextStyle(
                        color: inkSoft,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: onOk,
                style: FilledButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'OK, go to sign in',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 9),
                    Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LivenessSteps extends StatelessWidget {
  const _LivenessSteps({required this.activeStep, required this.challenges});

  final int activeStep;
  final List<LivenessChallenge> challenges;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? infraDarkAccent : teal;
    final foreground = theme.colorScheme.onSurface;
    final muted = dark ? infraDarkMutedText : inkSoft;
    final inactiveSurface = dark ? infraDarkControl : Colors.white;
    final inactiveBorder = dark ? infraDarkBorder : line;
    final completedForeground = dark ? deepNavy : Colors.white;

    final labels = [
      'Look straight',
      ...challenges.map((challenge) {
        switch (challenge) {
          case LivenessChallenge.turnLeft:
            return 'Turn left';
          case LivenessChallenge.turnRight:
            return 'Turn right';
          case LivenessChallenge.blink:
            return 'Blink';
        }
      }),
      'Captured',
    ];
    return Row(
      children: [
        for (var index = 0; index < labels.length; index++) ...[
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: index < activeStep
                      ? accent
                      : index == activeStep
                      ? dark
                            ? accent
                            : navy
                      : inactiveSurface,
                  child: index < activeStep
                      ? Icon(Icons.check, color: completedForeground, size: 16)
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: index == activeStep
                                ? completedForeground
                                : muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(height: 5),
                Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: index == activeStep ? foreground : muted,
                    fontSize: 10,
                    fontWeight: index == activeStep
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (index < labels.length - 1)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.only(bottom: 20),
                color: index < activeStep ? accent : inactiveBorder,
              ),
            ),
        ],
      ],
    );
  }
}

class _FaceFrame extends StatelessWidget {
  const _FaceFrame();

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Container(
        width: double.infinity,
        height: 460,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(220),
          border: Border.all(color: Colors.white70, width: 4),
        ),
      ),
      const Icon(
        Icons.face_retouching_natural,
        color: Colors.white38,
        size: 82,
      ),
      const Positioned(
        top: 16,
        child: Text(
          'Center your face in the frame',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _StepIcon extends StatelessWidget {
  const _StepIcon({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: color.withValues(alpha: .13),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: color, size: 23),
  );
}

class _VerificationNote extends StatelessWidget {
  const _VerificationNote();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? infraDarkAccent : teal;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your ID is used only to confirm your identity and is never shown publicly on reports or your profile.',
              style: TextStyle(
                color: dark ? infraDarkText : const Color(0xFF0E4F49),
                fontSize: 11.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IdUploadBox extends StatelessWidget {
  const _IdUploadBox({
    required this.label,
    required this.sublabel,
    required this.image,
    required this.onTap,
  });
  final String label;
  final String sublabel;
  final XFile? image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 126,
        decoration: BoxDecoration(
          color: image == null
              ? (dark ? infraDarkControl : Colors.white.withValues(alpha: .62))
              : (dark ? infraDarkAccent : green).withValues(alpha: .12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: image == null
                ? (dark ? infraDarkBorder : line)
                : (dark ? infraDarkAccent : green),
            width: 1.4,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: image == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: dark ? infraDarkSurface : sand,
                    child: Icon(
                      Icons.add_a_photo_outlined,
                      color: dark ? infraDarkMutedText : inkSoft,
                      size: 18,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    label,
                    style: TextStyle(
                      color: dark ? infraDarkText : navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sublabel,
                    style: TextStyle(
                      color: dark ? infraDarkMutedText : inkSoft,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  FutureBuilder<Uint8List>(
                    future: image!.readAsBytes(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white,
                            size: 28,
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }
                      return Image.memory(snapshot.data!, fit: BoxFit.cover);
                    },
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      color: Colors.black54,
                      child: Text(
                        '$label added',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _VerificationChecklist extends StatelessWidget {
  const _VerificationChecklist();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      _ChecklistRow('All four corners of the ID are visible'),
      SizedBox(height: 9),
      _ChecklistRow('Name and photo are clear and unedited'),
      SizedBox(height: 9),
      _ChecklistRow('ID is valid and not expired'),
    ],
  );
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle_outline,
          color: dark ? infraDarkAccent : teal,
          size: 17,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: dark ? theme.colorScheme.onSurface : ink,
              fontSize: 11.5,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassOrb extends StatelessWidget {
  const _GlassOrb({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _SignupProgress extends StatelessWidget {
  const _SignupProgress({this.activeStep = 1});
  final int activeStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    const steps = ['Account', 'ID check', 'Selfie'];
    final currentStep = activeStep.clamp(1, steps.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'STEP $currentStep OF ${steps.length}',
              style: TextStyle(
                color: dark ? infraDarkAccent : teal,
                fontSize: 10.5,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Text(
              steps[currentStep - 1],
              style: TextStyle(
                color: dark ? theme.colorScheme.onSurface : navy,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          label:
              'Step $currentStep of ${steps.length}: ${steps[currentStep - 1]}',
          child: Row(
            children: [
              for (var index = 1; index <= steps.length; index++) ...[
                Expanded(child: _ProgressSegment(active: currentStep >= index)),
                if (index < steps.length) const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            for (var index = 0; index < steps.length; index++)
              Expanded(
                child: Text(
                  steps[index],
                  textAlign: index == 0
                      ? TextAlign.left
                      : index == steps.length - 1
                      ? TextAlign.right
                      : TextAlign.center,
                  style: TextStyle(
                    color: index + 1 == currentStep
                        ? (dark ? theme.colorScheme.onSurface : navy)
                        : (dark ? theme.colorScheme.onSurfaceVariant : inkSoft),
                    fontSize: 10,
                    fontWeight: index + 1 == currentStep
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ProgressSegment extends StatelessWidget {
  const _ProgressSegment({this.active = false});
  final bool active;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 4,
      decoration: BoxDecoration(
        color: active
            ? (dark ? infraDarkAccent : teal)
            : (dark ? infraDarkBorder : line),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _SignupLabel extends StatelessWidget {
  const _SignupLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: dark ? theme.colorScheme.onSurfaceVariant : inkSoft,
          fontSize: 11,
          letterSpacing: .5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SignupIntroIcon extends StatelessWidget {
  const _SignupIntroIcon();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? infraDarkAccent : teal;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.groups_outlined, color: accent, size: 21),
    );
  }
}

class _SignupGroupHeading extends StatelessWidget {
  const _SignupGroupHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: infraMono(
              color: dark ? infraDarkAccent : teal,
              fontSize: 10,
              weight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(
              color: dark ? theme.colorScheme.onSurfaceVariant : inkSoft,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordRequirements extends StatelessWidget {
  const _PasswordRequirements({
    required this.hasLength,
    required this.hasUppercase,
    required this.hasNumber,
  });

  final bool hasLength;
  final bool hasUppercase;
  final bool hasNumber;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 0, bottom: 14),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          _RequirementChip(label: '8+ characters', valid: hasLength),
          _RequirementChip(label: '1 uppercase', valid: hasUppercase),
          _RequirementChip(label: '1 number', valid: hasNumber),
        ],
      ),
    );
  }
}

class _RequirementChip extends StatelessWidget {
  const _RequirementChip({required this.label, required this.valid});

  final String label;
  final bool valid;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final validColor = dark ? infraDarkAccent : green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: valid
            ? validColor.withValues(alpha: .12)
            : (dark ? infraDarkControl : Colors.white54),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: valid
              ? validColor.withValues(alpha: .28)
              : (dark ? infraDarkBorder : line),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            valid ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 13,
            color: valid ? validColor : (dark ? infraDarkMutedText : inkSoft),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: valid ? validColor : (dark ? infraDarkMutedText : inkSoft),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignupField extends StatelessWidget {
  const _SignupField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    required this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.onChanged,
    this.inputFormatters,
  });
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SignupLabel(label),
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            textCapitalization: label == 'Full legal name'
                ? TextCapitalization.words
                : TextCapitalization.none,
            obscureText: obscureText,
            onChanged: onChanged,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(
                icon,
                color: dark ? infraDarkMutedText : inkSoft,
              ),
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: dark
                  ? infraDarkControl
                  : Colors.white.withValues(alpha: .78),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: dark ? infraDarkBorder : line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: dark ? infraDarkBorder : navy.withValues(alpha: .12),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: dark ? infraDarkAccent : teal,
                  width: 1.6,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: red),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: red, width: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
