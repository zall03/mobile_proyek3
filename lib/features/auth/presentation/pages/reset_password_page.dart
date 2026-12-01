import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'login_page.dart';

/// Design Read (R-31 & DESIGN.md):
/// - Dial: ENERGY 2 / RHYTHM 2 / MOTION 1.
/// - Color (R-01): Banner tahapan memakai gradien `primaryDeep` ke `primaryMedium`
///   untuk penanda tahap akhir (3/3), sementara bar kekuatan sandi memakai warna
///   status fungsional (`danger`, `warningLight`, `success`).
/// - Layout (R-03, R-05): Tiga state responsif (ponsel <520px, tablet 520-860px,
///   desktop >=860px dua kolom) agar form dan indikator kekuatan kata sandi rapi
///   di semua ukuran layar tanpa overflow.
/// - Typography (R-06): `Playfair Display` untuk judul utama, `Plus Jakarta Sans`
///   untuk label input, indikator kekuatan kata sandi, dan tombol simpan.
/// - Spacing & Radius (R-11): Radius 20px untuk kartu utama, 14px untuk input dan
///   tombol utama, serta target sentuh minimal 48x48px pada tombol mata (visibility).
/// - Shadow (R-12): Bayangan lembut hanya pada kartu form utama untuk membedakan
///   permukaan form dari latar belakang.
/// - Icon & Motif (R-04): `eco_rounded` pada banner untuk identitas visual Dapur
///   Cerdas, `shield_outlined` dan `check_circle_rounded` relevan dengan keamanan sandi.
class ResetPasswordPage extends StatefulWidget {
  final String email;
  const ResetPasswordPage({super.key, required this.email});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _passwordSaved = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    if (!_passwordSaved && sl.isRegistered<AuthRepository>()) {
      sl<AuthRepository>().logout();
    }
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().resetPassword(
      newPassword: _passwordController.text,
    );
  }

  int _calculateStrengthScore(String password) {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 8) score++;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    if (hasLetter && hasDigit) score++;
    final hasUpperAndLower =
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[A-Z]').hasMatch(password);
    final hasSpecial = RegExp(r'[^a-zA-Z0-9]').hasMatch(password);
    if (password.length >= 10 && (hasUpperAndLower || hasSpecial)) score++;
    return score.clamp(1, 3);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthCubit>(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is PasswordResetSuccess) {
            _passwordSaved = true;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Kata sandi baru berhasil disimpan. Silakan masuk kembali.',
                  style: GoogleFonts.plusJakartaSans(fontSize: 13),
                ),
                backgroundColor: AppColors.primary,
              ),
            );
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (_) => false,
            );
          } else if (state is AuthFailure) {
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
                                    'Batalkan & Kembali',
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
                                      child: _ResetHeroBanner(
                                        email: widget.email,
                                        isCompact: false,
                                      ),
                                    ),
                                    const SizedBox(width: 24),
                                    Expanded(
                                      flex: 6,
                                      child: _buildPasswordCard(
                                        context,
                                        isLoading: isLoading,
                                        isCompact: false,
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                _ResetHeroBanner(
                                  email: widget.email,
                                  isCompact: !isTablet,
                                ),
                                const SizedBox(height: 16),
                                _buildPasswordCard(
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

  Widget _buildPasswordCard(
    BuildContext context, {
    required bool isLoading,
    required bool isCompact,
  }) {
    final cardPadding = isCompact ? 18.0 : 24.0;
    final password = _passwordController.text;
    final strengthScore = _calculateStrengthScore(password);
    final hasMinLength = password.length >= 8;
    final hasLetterAndDigit =
        RegExp(r'[a-zA-Z]').hasMatch(password) &&
        RegExp(r'\d').hasMatch(password);
    final hasMixedOrSymbol =
        (RegExp(r'[a-z]').hasMatch(password) &&
            RegExp(r'[A-Z]').hasMatch(password)) ||
        RegExp(r'[^a-zA-Z0-9]').hasMatch(password);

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
                    Icons.shield_outlined,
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
                        'Atur Kata Sandi Baru',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: isCompact ? 15 : 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Kode OTP terverifikasi. Silakan buat kata sandi baru.',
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
              'Kata Sandi Baru',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscureNew,
              textInputAction: TextInputAction.next,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.ink,
              ),
              decoration: _inputDecoration(
                hint: 'Minimal 8 karakter',
                prefixIcon: Icons.lock_outline,
                obscure: _obscureNew,
                onToggleObscure: () =>
                    setState(() => _obscureNew = !_obscureNew),
              ),
              validator: (v) => (v == null || v.length < 8)
                  ? 'Kata sandi minimal 8 karakter'
                  : null,
            ),
            const SizedBox(height: 12),
            _PasswordStrengthSection(
              score: strengthScore,
              hasMinLength: hasMinLength,
              hasLetterAndDigit: hasLetterAndDigit,
              hasMixedOrSymbol: hasMixedOrSymbol,
            ),
            const SizedBox(height: 16),
            Text(
              'Konfirmasi Kata Sandi Baru',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _confirmController,
              obscureText: _obscureConfirm,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _handleSubmit(context),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.ink,
              ),
              decoration: _inputDecoration(
                hint: 'Ketik ulang kata sandi baru',
                prefixIcon: Icons.lock_reset_outlined,
                obscure: _obscureConfirm,
                onToggleObscure: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Konfirmasi kata sandi wajib diisi';
                }
                if (v != _passwordController.text) {
                  return 'Konfirmasi kata sandi tidak cocok';
                }
                return null;
              },
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : () => _handleSubmit(context),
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
                        'Simpan Kata Sandi Baru',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Demi keamanan akun, Bunda akan diarahkan untuk masuk ulang menggunakan kata sandi baru.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
    required bool obscure,
    required VoidCallback onToggleObscure,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        color: AppColors.textGrey,
      ),
      prefixIcon: Icon(prefixIcon, size: 20, color: AppColors.textSecondary),
      suffixIcon: IconButton(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        tooltip: obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
        icon: Icon(
          obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          size: 20,
          color: AppColors.textSecondary,
        ),
        onPressed: onToggleObscure,
      ),
      filled: true,
      fillColor: AppColors.bgGradientStart,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.danger, width: 2),
      ),
    );
  }
}

class _PasswordStrengthSection extends StatelessWidget {
  final int score;
  final bool hasMinLength;
  final bool hasLetterAndDigit;
  final bool hasMixedOrSymbol;

  const _PasswordStrengthSection({
    required this.score,
    required this.hasMinLength,
    required this.hasLetterAndDigit,
    required this.hasMixedOrSymbol,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeColor;
    final String label;
    switch (score) {
      case 1:
        activeColor = AppColors.danger;
        label = 'Lemah';
        break;
      case 2:
        activeColor = AppColors.warning;
        label = 'Cukup Kuat';
        break;
      case 3:
        activeColor = AppColors.success;
        label = 'Kuat';
        break;
      default:
        activeColor = AppColors.border;
        label = 'Belum diisi';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgTintLighter,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kekuatan Kata Sandi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: score == 0 ? AppColors.textSecondary : activeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(3, (index) {
              final isFilled = index < score;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < 2 ? 6 : 0),
                  height: 6,
                  decoration: BoxDecoration(
                    color: isFilled ? activeColor : AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          _RequirementRow(
            met: hasMinLength,
            text: 'Minimal 8 karakter (wajib)',
          ),
          const SizedBox(height: 4),
          _RequirementRow(
            met: hasLetterAndDigit,
            text: 'Kombinasi huruf dan angka',
          ),
          const SizedBox(height: 4),
          _RequirementRow(
            met: hasMixedOrSymbol,
            text: 'Huruf besar/kecil atau simbol (disarankan)',
          ),
        ],
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  final bool met;
  final String text;

  const _RequirementRow({required this.met, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 15,
          color: met ? AppColors.success : AppColors.textGrey,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: met ? FontWeight.w600 : FontWeight.w400,
              color: met ? AppColors.ink : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ResetHeroBanner extends StatelessWidget {
  final String email;
  final bool isCompact;

  const _ResetHeroBanner({required this.email, required this.isCompact});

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
                      'Langkah 3 dari 3: Kata Sandi Baru',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Buat Kata Sandi Baru',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isCompact ? 22 : 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Verifikasi OTP berhasil. Gunakan kombinasi kata sandi yang mudah Bunda ingat namun sulit ditebak orang lain.',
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
                      value: 1.0,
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
