import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../../domain/usecases/change_password_usecase.dart';

/// Halaman Ubah Kata Sandi — dedicated page (bukan dialog).
/// Desain white card serasi ResetPasswordPage dan ProfilePage baru.
/// Guard: jika user bukan provider email, diarahkan kembali.
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  bool _isGuarded = false;

  @override
  void initState() {
    super.initState();
    _checkProviderGuard();
    _newCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  /// Guard: cek provider. Jika bukan email, tampilkan pesan & arahkan kembali.
  void _checkProviderGuard() {
    final supaUser = Supabase.instance.client.auth.currentUser;
    if (supaUser == null) {
      _isGuarded = true;
      return;
    }
    final identities = supaUser.identities ?? [];
    final providers = identities.map((i) => i.provider).toList();
    final metaProviders = supaUser.appMetadata['providers'];
    final providerList = <String>[
      ...providers,
      if (metaProviders is List)
        ...metaProviders.map((e) => e.toString()),
    ];
    final hasGoogle = providerList.any((p) => p == 'google');
    final hasEmail = providerList.any((p) => p == 'email');
    _isGuarded = !hasEmail || hasGoogle;
  }

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  int _strengthScore(String password) {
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

  String _strengthLabel(int score) {
    switch (score) {
      case 1:
        return 'Lemah';
      case 2:
        return 'Cukup';
      case 3:
        return 'Kuat';
      default:
        return '';
    }
  }

  Color _strengthColor(int score) {
    switch (score) {
      case 1:
        return AppColors.danger;
      case 2:
        return AppColors.warningLight;
      case 3:
        return AppColors.success;
      default:
        return AppColors.border;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    final result = await sl<ChangePasswordUsecase>().call(
      currentPassword: _currentCtrl.text,
      newPassword: _newCtrl.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold(
      (f) => _showSnackbar(_translateError(f.message), isError: true),
      (_) {
        _showSnackbar('Kata sandi berhasil diperbarui');
        Navigator.pop(context);
      },
    );
  }

  String _translateError(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid credentials')) {
      return 'Kata sandi saat ini salah.';
    }
    if (lower.contains('same_password') ||
        lower.contains('different from the old')) {
      return 'Kata sandi baru harus berbeda dari sebelumnya.';
    }
    if (lower.contains('at least')) {
      return 'Kata sandi minimal 8 karakter.';
    }
    if (lower.contains('rate limit') ||
        lower.contains('only request this once')) {
      return 'Terlalu banyak percobaan. Tunggu beberapa saat.';
    }
    return msg;
  }

  void _showSnackbar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.plusJakartaSans(fontSize: 13)),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isGuarded) {
      return _buildGuardedView();
    }

    final password = _newCtrl.text;
    final score = _strengthScore(password);
    final hasMinLength = password.length >= 8;
    final hasLetterAndDigit =
        RegExp(r'[a-zA-Z]').hasMatch(password) &&
        RegExp(r'\d').hasMatch(password);
    final hasMixedOrSymbol =
        (RegExp(r'[a-z]').hasMatch(password) &&
            RegExp(r'[A-Z]').hasMatch(password)) ||
        RegExp(r'[^a-zA-Z0-9]').hasMatch(password);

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tombol kembali
                Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    label: 'Kembali',
                    button: true,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Hero banner
                _HeroBanner(),
                const SizedBox(height: 20),

                // Form card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x08000000),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Kata sandi saat ini
                        Text(
                          'Kata Sandi Saat Ini',
                          style: _labelStyle(),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _currentCtrl,
                          obscureText: _obscureCurrent,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: AppColors.ink,
                          ),
                          decoration: _inputDecoration(
                            'Masukkan kata sandi saat ini',
                            Icons.lock_outline_rounded,
                            obscure: _obscureCurrent,
                            onToggle: () {
                              setState(
                                () => _obscureCurrent = !_obscureCurrent,
                              );
                            },
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Kata sandi saat ini wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Kata sandi baru
                        Text('Kata Sandi Baru', style: _labelStyle()),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _newCtrl,
                          obscureText: _obscureNew,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: AppColors.ink,
                          ),
                          decoration: _inputDecoration(
                            'Minimal 8 karakter',
                            Icons.lock_outline_rounded,
                            obscure: _obscureNew,
                            onToggle: () {
                              setState(() => _obscureNew = !_obscureNew);
                            },
                          ),
                          validator: (v) {
                            if (v == null || v.length < 8) {
                              return 'Kata sandi baru minimal 8 karakter';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Strength indicator
                        if (password.isNotEmpty) ...[
                          Row(
                            children: [
                              Text(
                                'Kekuatan:',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.textGrey,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _strengthLabel(score),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _strengthColor(score),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(3, (i) {
                              final active = i < score;
                              return Expanded(
                                child: Container(
                                  height: 4,
                                  margin: EdgeInsets.only(
                                    right: i < 2 ? 6 : 0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? _strengthColor(score)
                                        : AppColors.border,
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
                          const SizedBox(height: 20),
                        ],

                        // Konfirmasi kata sandi baru
                        Text(
                          'Konfirmasi Kata Sandi Baru',
                          style: _labelStyle(),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _confirmCtrl,
                          obscureText: _obscureConfirm,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: AppColors.ink,
                          ),
                          decoration: _inputDecoration(
                            'Ketik ulang kata sandi baru',
                            Icons.lock_outline_rounded,
                            obscure: _obscureConfirm,
                            onToggle: () {
                              setState(
                                () => _obscureConfirm = !_obscureConfirm,
                              );
                            },
                          ),
                          validator: (v) {
                            if (v != _newCtrl.text) {
                              return 'Konfirmasi kata sandi tidak cocok';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 28),

                        // Tombol simpan
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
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
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Halaman jika user non-email (guard view)
  Widget _buildGuardedView() {
    return Scaffold(
      backgroundColor: AppColors.bgGradientStart,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgGradientStart, AppColors.bgGradientEnd],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    label: 'Kembali',
                    button: true,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.shield_outlined,
                          size: 28,
                          color: Color(0xFF4B5EFF),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Akun Google',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Kata sandi akun Anda dikelola oleh Google. '
                        'Untuk mengubah kata sandi, silakan kelola langsung '
                        'melalui pengaturan Akun Google Anda.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Kembali ke Profil',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TextStyle _labelStyle() => GoogleFonts.plusJakartaSans(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  InputDecoration _inputDecoration(
    String hint,
    IconData icon, {
    required bool obscure,
    required VoidCallback onToggle,
  }) =>
      InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          color: AppColors.textGrey,
        ),
        prefixIcon: Icon(icon, size: 19, color: AppColors.textGrey),
        suffixIcon: Semantics(
          label: obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
          button: true,
          child: IconButton(
            icon: Icon(
              obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: AppColors.textGrey,
            ),
            onPressed: onToggle,
          ),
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

// ─── Sub-widgets ────────────────────────────────────────────────────────────

class _HeroBanner extends StatelessWidget {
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
                  size: 110,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        size: 20,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Keamanan Akun',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ubah Kata Sandi',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Gunakan kombinasi kata sandi yang mudah '
                    'Bunda ingat namun sulit ditebak orang lain.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.92),
                      height: 1.5,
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
