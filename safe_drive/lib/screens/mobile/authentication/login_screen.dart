import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/validators.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_logo.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';

/// Driver/public-user sign-in surface.
///
/// This is a preview workflow: form values are validated locally and the
/// session token flow is prepared in AuthService, but no real credentials are
/// verified until the ASP.NET Core Web API is connected.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: SampleData.currentUser.email,
    );
    _passwordController = TextEditingController(text: 'SafeDrive123!');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isLoading) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await SafeDriveRepository.instance.auth.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Welcome back, ${result.user.fullName}.')),
        );
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showResetNote() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Password reset will be handled by the Safe Drive API.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 470),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _BrandPanel(),
                  const SizedBox(height: 18),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t('Sign in', 'အကောင့်ဝင်ရောက်ရန်'),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            AppStrings.t(
                              'Use your Safe Drive driver or public-user account.',
                              'သင့် Safe Drive ယာဉ်မောင်း (သို့) အများပြည်သူ အကောင့်ဖြင့် ဝင်ပါ။',
                            ),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 20),
                          AppTextField(
                            controller: _emailController,
                            label: AppStrings.t('Email address', 'အီးမေးလ်လိပ်စာ'),
                            hint: 'you@example.com',
                            prefixIcon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: Validators.email,
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            controller: _passwordController,
                            label: AppStrings.t('Password', 'စကားဝှက်'),
                            hint: AppStrings.t(
                              'Enter your password',
                              'စကားဝှက် ရိုက်ထည့်ပါ',
                            ),
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            validator: Validators.password,
                            onFieldSubmitted: (_) => _signIn(),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _showResetNote,
                              child: Text(
                                AppStrings.t(
                                  'Forgot password?',
                                  'စကားဝှက် မေ့နေပါသလား?',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          AppButton(
                            label: AppStrings.t('Sign in', 'ဝင်ရောက်မည်'),
                            icon: Icons.arrow_forward_rounded,
                            isFullWidth: true,
                            isLoading: _isLoading,
                            onPressed: _signIn,
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            label: AppStrings.t(
                              'Create an account',
                              'အကောင့်အသစ် ဖွင့်မည်',
                            ),
                            variant: AppButtonVariant.outline,
                            isFullWidth: true,
                            onPressed: () {
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.register);
                            },
                          ),
                          const SizedBox(height: 16),
                          InfoBanner(
                            title: 'Preview sign-in',
                            message:
                                'Credentials are prefilled for the interface '
                                'preview. Authentication will connect to the '
                                'ASP.NET Core API.',
                            tone: BannerTone.warning,
                            icon: Icons.science_outlined,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context)
                          .pushNamed(AppRoutes.adminLogin);
                    },
                    icon: const Icon(Icons.space_dashboard_outlined, size: 17),
                    label: Text(
                      AppStrings.t(
                        'Open administrator dashboard',
                        'စီမံခန့်ခွဲသူ ဒက်ရှ်ဘုတ် ဖွင့်မည်',
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '${AppConstants.appName} • ${AppConstants.serviceArea}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -70,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.14),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: -70,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 18,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppLogo(
                  size: 40,
                  light: true,
                  subtitle: 'SMART ROAD SAFETY',
                ),
                const SizedBox(height: 24),
                const Text(
                  'Every safer choice\nstarts here.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                    height: 1.16,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Report hazards, prepare for emergencies and help build a '
                  'safer road network for Taungoo.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.66),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _FeaturePill(
                      icon: Icons.shield_outlined,
                      label: 'Road safety',
                    ),
                    const SizedBox(width: 8),
                    _FeaturePill(
                      icon: Icons.location_city_outlined,
                      label: 'Taungoo',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.secondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
