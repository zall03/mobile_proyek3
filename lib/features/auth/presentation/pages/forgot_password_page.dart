import 'package:cloudflare_turnstile/cloudflare_turnstile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'forgot_password_otp_page.dart';

/// Design Read (R-31 & DESIGN.md):
/// - Dial: ENERGY 2 / RHYTHM 2 / MOTION 1.
/// - Color (R-01): Gradien `primaryDeep` ke `primary` pada banner tahapan memberi
///   hierarki level 1 di atas latar `bgGradientStart` dan kartu putih `cardWhite`.
/// - Layout (R-03, R-05): Tiga state responsif (ponsel <520px, tablet 520-860px,
///   desktop >=860px dua kolom) agar tidak menjadi tumpukan sempit yang ditarik lebar.
/// - Typography (R-06): `Playfair Display` untuk judul utama yang hangat dan maternal,
///   `Plus Jakarta Sans` untuk label, input, dan tombol demi keterbacaan form.
/// - Spacing & Radius (R-11): Padding skala mobile 16-18px dan desktop 24px; radius
///   20px untuk kartu utama, 14px untuk input dan tombol, 9999px untuk chip tahapan.
/// - Shadow (R-12): Bayangan lembut hanya pada kartu form putih sebagai penanda elevasi.
/// - Icon & Motif (R-04): `eco_rounded` memotong sudut kanan atas banner sebagai motif
///   identitas Dapur Cerdas; `lock_reset_rounded` dan `mail_outline` relevan dengan aksi.
class ForgotPasswordPage extends StatefulWidget {
  final String initialEmail;
  final bool? enableCaptcha;

  const ForgotPasswordPage({
    super.key,
    this.initialEmail = '',
    this.enableCaptcha,
  });

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  TurnstileController? _turnstileController;
  String? _captchaToken;

  bool get _isCaptchaActive =>
      widget.enableCaptcha ?? AppConfig.turnstileSiteKey.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
    if (_isCaptchaActive) {
      _turnstileController = TurnstileController();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _turnstileController?.dispose();
    super.dispose();
  }

  void _handleSend(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    if (_isCaptchaActive && _captchaToken == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Harap selesaikan verifikasi keamanan (Captcha) terlebih dahulu.',
            style: GoogleFonts.plusJakartaSans(fontSize: 13),
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().sendPasswordResetOtp(
      email: _emailController.text.trim(),
      captchaToken: _captchaToken,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthCubit>(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is PasswordResetOtpSent) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ForgotPasswordOtpPage(email: state.email),
              ),
            );
          } else if (state is AuthFailure) {
            if (_isCaptchaActive) {
              _turnstileController?.refreshToken();
              setState(() => _captchaToken = null);
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13),
                ),
                backgroundColor: AppColors.danger,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return Scaffold(
            backgroundColor: AppColors.bgGradientStart,
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.bgGradientStart, AppColors.bgGradientEnd],
                ),
              ),
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final isDesktop = width >= 860;
                    final isTablet = width >= 520 && width < 860;
                    final horizontalPadding = isDesktop
                        ? 32.0
                        : (isTablet ? 24.0 : 16.0);
                    final verticalPadding = isDesktop
                        ? 32.0
                        : (isTablet ? 24.0 : 12.0);
                    final maxContentWidth = isDesktop
                        ? 920.0
                        : (isTablet ? 500.0 : double.infinity);

                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: verticalPadding,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: maxContentWidth,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _TopBackBar(
                                onBack: () => Navigator.pop(context),
                              ),
                              SizedBox(height: isDesktop ? 20 : 12),
                              if (isDesktop)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: _HeroStepBanner(
                                        isCompact: false,
                                      ),
                                    ),
                                    const SizedBox(width: 24),
                                    Expanded(
                                      flex: 6,
                                      child: _buildFormCard(
                                        context,
                                        isLoading: isLoading,
                                        isCompact: false,
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                _HeroStepBanner(isCompact: !isTablet),
                                const SizedBox(height: 16),
                                _buildFormCard(
                                  context,
                                  isLoading: isLoading,
                                  isCompact: !isTablet,
                                ),
                              ],
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFormCard(
    BuildContext context, {
    required bool isLoading,
    required bool isCompact,
  }) {
    final cardPadding = isCompact ? 18.0 : 24.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAccent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.mail_lock_outlined,
                    size: 22,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Konfirmasi Email Akun',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: isCompact ? 15 : 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Kode verifikasi 6 digit akan dikirim ke kotak masuk Bunda.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Email Terdaftar',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onFieldSubmitted: (_) => _handleSend(context),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.ink,
              ),
              decoration: InputDecoration(
                hintText: 'bunda@email.com',
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.textGrey,
                ),
                prefixIcon: const Icon(
                  Icons.mail_outline,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                filled: true,
                fillColor: AppColors.bgGradientStart,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.danger),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.danger,
                    width: 2,
                  ),
                ),
              ),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return 'Email wajib diisi';
                if (!value.contains('@') || !value.contains('.')) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            if (_isCaptchaActive) ...[
              const SizedBox(height: 16),
              Center(
                child: CloudflareTurnstile(
                  siteKey: AppConfig.turnstileSiteKey,
                  controller: _turnstileController,
                  options: TurnstileOptions(
                    size: TurnstileSize.flexible,
                    theme: TurnstileTheme.light,
                  ),
                  onTokenReceived: (token) {
                    setState(() => _captchaToken = token);
                  },
                  onTokenExpired: () {
                    setState(() => _captchaToken = null);
                  },
                  onError: (_) {
                    setState(() => _captchaToken = null);
                  },
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : () => _handleSend(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Kirim Kode OTP ke Email',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bgTintLighter,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.primaryMedium,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Periksa juga folder Spam atau Promosi bila email kode OTP belum terlihat dalam 1 menit.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBackBar extends StatelessWidget {
  final VoidCallback onBack;
  const _TopBackBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onBack,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        label: Text(
          'Kembali ke Halaman Masuk',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _HeroStepBanner extends StatelessWidget {
  final bool isCompact;
  const _HeroStepBanner({required this.isCompact});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryDeep, AppColors.primaryMedium],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              top: -18,
              child: ExcludeSemantics(
                child: Icon(
                  Icons.eco_rounded,
                  size: isCompact ? 105 : 125,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isCompact ? 18 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Langkah 1 dari 3: Konfirmasi Email',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Lupa Kata Sandi',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isCompact ? 22 : 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Masukkan alamat email akun Bunda. Kami akan mengirimkan kode OTP 6 digit untuk memverifikasi kepemilikan akun sebelum membuat kata sandi baru.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isCompact ? 12.5 : 13.5,
                      color: Colors.white.withValues(alpha: 0.92),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: 1 / 3,
                      minHeight: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.accentOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
