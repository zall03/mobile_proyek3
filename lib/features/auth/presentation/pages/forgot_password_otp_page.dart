import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'reset_password_page.dart';

/// Design Read (R-31 & DESIGN.md):
/// - Dial: ENERGY 2 / RHYTHM 2 / MOTION 1.
/// - Color (R-01): Banner tahapan memakai gradien `primaryDeep` ke `primaryMedium`
///   untuk menjaga kontinuitas visual dari langkah pertama, dengan aksen `accentOrange`
///   pada bar progres.
/// - Layout (R-03, R-05): Tiga state responsif (ponsel <520px, tablet 520-860px,
///   desktop >=860px dua kolom). Lebar kotak OTP dihitung dinamis dari lebar kontainer
///   agar bebas overflow horizontal di layar sempit.
/// - Typography (R-06): `Playfair Display` pada judul utama, `Plus Jakarta Sans` pada
///   instruksi, kotak digit OTP, dan tombol aksi.
/// - Spacing & Radius (R-11): Radius 20px untuk kartu utama, 14px untuk kotak OTP dan
///   tombol utama, serta jarak antar target sentuh minimal 8px dengan tinggi >=48px.
/// - Shadow (R-12): Bayangan lembut khusus pada kartu form putih sebagai elevasi utama.
/// - Icon & Motif (R-04): `eco_rounded` pada sudut banner untuk motif identitas produk,
///   `mark_email_read_outlined` relevan dengan verifikasi kode email.
class ForgotPasswordOtpPage extends StatefulWidget {
  final String email;
  const ForgotPasswordOtpPage({super.key, required this.email});

  @override
  State<ForgotPasswordOtpPage> createState() => _ForgotPasswordOtpPageState();
}

class _ForgotPasswordOtpPageState extends State<ForgotPasswordOtpPage> {
  final _otpController = TextEditingController();
  Timer? _timer;
  int _secondsRemaining = 60;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining <= 1) {
          timer.cancel();
          _secondsRemaining = 0;
        } else {
          _secondsRemaining--;
        }
      });
    });
  }

  void _handleVerify(BuildContext context) {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Masukkan kode OTP 6 digit terlebih dahulu.',
            style: GoogleFonts.plusJakartaSans(fontSize: 13),
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isVerifying = true);
    context.read<AuthCubit>().verifyPasswordResetOtp(
      email: widget.email,
      otpCode: otp,
    );
  }

  void _handleResend(BuildContext context) {
    FocusScope.of(context).unfocus();
    setState(() => _isVerifying = false);
    context.read<AuthCubit>().resendPasswordResetOtp(email: widget.email);
  }

  String _maskEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 1) return email;
    final name = email.substring(0, at);
    final domain = email.substring(at);
    final visible = name.length > 2 ? name.substring(0, 2) : name[0];
    return '$visible***$domain';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthCubit>(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is PasswordResetOtpVerified) {
            _timer?.cancel();
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => ResetPasswordPage(email: state.email),
              ),
            );
          } else if (state is PasswordResetOtpResent) {
            _otpController.clear();
            _startTimer();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Kode OTP baru telah dikirim ke email Bunda.',
                  style: GoogleFonts.plusJakartaSans(fontSize: 13),
                ),
                backgroundColor: AppColors.primary,
              ),
            );
          } else if (state is AuthFailure) {
            setState(() => _isVerifying = false);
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
          final canResend = _secondsRemaining == 0;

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
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () => Navigator.pop(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    minimumSize: const Size(48, 48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    'Ubah Alamat Email',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: isDesktop ? 20 : 12),
                              if (isDesktop)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: _OtpHeroBanner(
                                        maskedEmail: _maskEmail(widget.email),
                                        isCompact: false,
                                      ),
                                    ),
                                    const SizedBox(width: 24),
                                    Expanded(
                                      flex: 6,
                                      child: _buildOtpCard(
                                        context,
                                        isLoading: isLoading,
                                        canResend: canResend,
                                        isCompact: false,
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                _OtpHeroBanner(
                                  maskedEmail: _maskEmail(widget.email),
                                  isCompact: !isTablet,
                                ),
                                const SizedBox(height: 16),
                                _buildOtpCard(
                                  context,
                                  isLoading: isLoading,
                                  canResend: canResend,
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

  Widget _buildOtpCard(
    BuildContext context, {
    required bool isLoading,
    required bool canResend,
    required bool isCompact,
  }) {
    final cardPadding = isCompact ? 18.0 : 24.0;
    final otpReady = _otpController.text.trim().length == 6;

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
      child: LayoutBuilder(
        builder: (context, cardConstraints) {
          final availableWidth = cardConstraints.maxWidth;
          final fieldWidth = ((availableWidth - 40) / 6).clamp(36.0, 48.0);
          final fieldHeight = (fieldWidth * 1.15).clamp(46.0, 54.0);

          return Column(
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
                      Icons.mark_email_read_outlined,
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
                          'Masukkan 6 Digit Kode OTP',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: isCompact ? 15 : 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Dikirim ke ${_maskEmail(widget.email)}',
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
                'Kode Verifikasi OTP',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              PinCodeTextField(
                appContext: context,
                controller: _otpController,
                autoDisposeControllers: false,
                length: 6,
                hapticFeedbackTypes: HapticFeedbackTypes.vibrate,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autoFocus: true,
                enablePinAutofill: true,
                enabled: !isLoading,
                onChanged: (_) {
                  if (mounted) setState(() {});
                },
                onCompleted: (_) => _handleVerify(context),
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(14),
                  fieldHeight: fieldHeight,
                  fieldWidth: fieldWidth,
                  activeColor: AppColors.primary,
                  activeFillColor: AppColors.bgGradientStart,
                  selectedColor: AppColors.primary,
                  selectedFillColor: AppColors.cardWhite,
                  inactiveColor: AppColors.border,
                  inactiveFillColor: AppColors.bgGradientStart,
                ),
                textStyle: GoogleFonts.plusJakartaSans(
                  fontSize: isCompact ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
                errorAnimationController: null,
              ),
              const SizedBox(height: 8),
              Center(
                child: canResend
                    ? TextButton.icon(
                        onPressed: isLoading
                            ? null
                            : () => _handleResend(context),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(
                          'Kirim Ulang Kode OTP',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Kirim ulang kode tersedia dalam $_secondsRemaining detik',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (isLoading || !otpReady)
                      ? null
                      : () => _handleVerify(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: (isLoading && _isVerifying)
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Verifikasi & Lanjut Buat Sandi Baru',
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
                      Icons.lock_clock_outlined,
                      size: 18,
                      color: AppColors.primaryMedium,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Kode ini bersifat rahasia dan hanya berlaku sementara. Jangan bagikan kepada siapa pun.',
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
          );
        },
      ),
    );
  }
}

class _OtpHeroBanner extends StatelessWidget {
  final String maskedEmail;
  final bool isCompact;

  const _OtpHeroBanner({
    required this.maskedEmail,
    required this.isCompact,
  });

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
                      'Langkah 2 dari 3: Verifikasi OTP',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Cek Email Bunda',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isCompact ? 22 : 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kami telah mengirimkan 6 digit kode pemulihan ke $maskedEmail. Masukkan kode tersebut untuk membuka formulir kata sandi baru.',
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
                      value: 2 / 3,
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
