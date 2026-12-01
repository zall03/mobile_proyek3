import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../child/domain/entities/child.dart';
import '../../../pregnancy/domain/entities/pregnancy.dart';
import '../../domain/utils/nutrition_helpers.dart';
import '../cubit/nutrition_state.dart';

class HeaderMode extends StatelessWidget {
  final NutritionLoaded state;
  final VoidCallback onAddFood;
  final ValueChanged<NutritionMode> onSelectMode;
  final ValueChanged<Child> onSelectChild;
  final ValueChanged<Pregnancy> onSelectPregnancy;

  const HeaderMode({
    super.key,
    required this.state,
    required this.onAddFood,
    required this.onSelectMode,
    required this.onSelectChild,
    required this.onSelectPregnancy,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileSelectorCard(
          state: state,
          onSelectMode: onSelectMode,
          onSelectChild: onSelectChild,
          onSelectPregnancy: onSelectPregnancy,
        ),
        const SizedBox(height: 16),
        _HeroBanner(
          state: state,
          onAddFood: onAddFood,
        ),
      ],
    );
  }
}

class _ProfileSelectorCard extends StatelessWidget {
  final NutritionLoaded state;
  final ValueChanged<NutritionMode> onSelectMode;
  final ValueChanged<Child> onSelectChild;
  final ValueChanged<Pregnancy> onSelectPregnancy;

  const _ProfileSelectorCard({
    required this.state,
    required this.onSelectMode,
    required this.onSelectChild,
    required this.onSelectPregnancy,
  });

  @override
  Widget build(BuildContext context) {
    final canSelectIbu = state.hasPregnancies;
    final canSelectAnak = state.hasChildren;
    final hasLactationChild = state.children.any(
      (c) =>
          (calculateAgeInCalendarMonths(c.birthDate, now: state.today) ??
                  c.ageInMonths) <
              6 &&
          c.pregnancyId != null &&
          c.pregnancyId!.isNotEmpty,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profil yang dipantau',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pilih mode pemantauan. Catatan makanan ibu dan anak disimpan terpisah sesuai subjek.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ModeButton(
                label: 'Nutrisi Anak',
                icon: Icons.child_care_rounded,
                selected: state.mode == NutritionMode.anak,
                enabled: canSelectAnak,
                onTap: () => onSelectMode(NutritionMode.anak),
              ),
              _ModeButton(
                label: 'Nutrisi Ibu',
                icon: Icons.pregnant_woman_rounded,
                selected: state.mode == NutritionMode.ibu,
                enabled: canSelectIbu,
                onTap: () => onSelectMode(NutritionMode.ibu),
              ),
              if (hasLactationChild || state.mode == NutritionMode.menyusui)
                _ModeButton(
                  label: 'Ibu Menyusui (0-5 bln)',
                  icon: Icons.favorite_outline_rounded,
                  selected: state.mode == NutritionMode.menyusui,
                  enabled: hasLactationChild,
                  onTap: () => onSelectMode(NutritionMode.menyusui),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.mode == NutritionMode.ibu)
            _PregnancyDropdown(
              state: state,
              onSelectPregnancy: onSelectPregnancy,
            )
          else
            _ChildDropdown(
              state: state,
              onSelectChild: onSelectChild,
            ),
          if (!canSelectIbu && state.mode != NutritionMode.ibu) ...[
            const SizedBox(height: 8),
            Text(
              'Belum ada data kehamilan. Tambahkan kehamilan di menu 1000 HPK untuk membuka Nutrisi Ibu.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: AppColors.textTertiary,
                height: 1.4,
              ),
            ),
          ],
          if (!canSelectAnak && state.mode == NutritionMode.ibu) ...[
            const SizedBox(height: 8),
            Text(
              'Belum ada profil anak. Tambahkan profil anak di menu 1000 HPK untuk membuka Nutrisi Anak.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: AppColors.textTertiary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? AppColors.primaryDark
        : (enabled ? AppColors.bgTintLighter : const Color(0xFFF1F5F9));
    final fgColor = selected
        ? Colors.white
        : (enabled ? AppColors.primaryDark : AppColors.textTertiary);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.primaryDark : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: fgColor),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: fgColor,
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

class _ChildDropdown extends StatelessWidget {
  final NutritionLoaded state;
  final ValueChanged<Child> onSelectChild;

  const _ChildDropdown({
    required this.state,
    required this.onSelectChild,
  });

  @override
  Widget build(BuildContext context) {
    final child = state.selectedChild;
    if (child == null) {
      return const _SubjectStaticBox(
        icon: Icons.child_care_rounded,
        title: 'Belum ada profil anak',
        subtitle: 'Tambahkan profil anak di menu 1000 HPK',
      );
    }

    final months =
        state.childAgeMonths ??
        calculateAgeInCalendarMonths(child.birthDate, now: state.today) ??
        child.ageInMonths;

    return _SubjectPickerBox(
      icon: Icons.child_care_rounded,
      title: child.name,
      subtitle:
          '$months bulan · ${child.gender == 'female' ? 'Perempuan' : 'Laki-laki'}',
      canPick: state.children.length > 1,
      onTap: state.children.length > 1
          ? () => _showChildSheet(context)
          : null,
    );
  }

  Future<void> _showChildSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pilih Profil Anak',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.primaryDark),
                      tooltip: 'Tutup pemilih anak',
                      onPressed: () => Navigator.pop(sheetCtx),
                    ),
                  ],
                ),
              ),
              for (final c in state.children)
                ListTile(
                  minVerticalPadding: 12,
                  leading: const Icon(
                    Icons.child_care_rounded,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    c.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  subtitle: Text(
                    '${calculateAgeInCalendarMonths(c.birthDate, now: state.today) ?? c.ageInMonths} bulan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: c.id == state.selectedChild?.id
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    onSelectChild(c);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PregnancyDropdown extends StatelessWidget {
  final NutritionLoaded state;
  final ValueChanged<Pregnancy> onSelectPregnancy;

  const _PregnancyDropdown({
    required this.state,
    required this.onSelectPregnancy,
  });

  @override
  Widget build(BuildContext context) {
    final pregnancy = state.selectedPregnancy;
    if (pregnancy == null) {
      return const _SubjectStaticBox(
        icon: Icons.pregnant_woman_rounded,
        title: 'Belum ada kehamilan',
        subtitle: 'Catat kehamilan di menu 1000 HPK',
      );
    }

    final hphtStr = DateFormat('d MMM yyyy', 'id').format(pregnancy.hphtDate);
    final statusLabel = pregnancy.isActive ? 'Kehamilan aktif' : 'Riwayat kehamilan';

    return _SubjectPickerBox(
      icon: Icons.pregnant_woman_rounded,
      title: pregnancy.motherName.isNotEmpty ? pregnancy.motherName : 'Profil Ibu',
      subtitle: '$statusLabel · HPHT $hphtStr',
      canPick: state.pregnancies.length > 1,
      onTap: state.pregnancies.length > 1
          ? () => _showPregnancySheet(context)
          : null,
    );
  }

  Future<void> _showPregnancySheet(BuildContext context) async {
    final df = DateFormat('d MMM yyyy', 'id');
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pilih Kehamilan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.primaryDark),
                      tooltip: 'Tutup pemilih kehamilan',
                      onPressed: () => Navigator.pop(sheetCtx),
                    ),
                  ],
                ),
              ),
              for (final p in state.pregnancies)
                ListTile(
                  minVerticalPadding: 12,
                  leading: const Icon(
                    Icons.pregnant_woman_rounded,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    p.motherName.isNotEmpty ? p.motherName : 'Kehamilan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  subtitle: Text(
                    'HPHT ${df.format(p.hphtDate)} · HPL ${df.format(p.dueDate)}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: p.id == state.selectedPregnancy?.id
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    onSelectPregnancy(p);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectStaticBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SubjectStaticBox({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgTintLighter,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryDark),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  subtitle,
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
    );
  }
}

class _SubjectPickerBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool canPick;
  final VoidCallback? onTap;

  const _SubjectPickerBox({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.canPick,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final child = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgTintLighter,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryDark),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (canPick)
            const Icon(
              Icons.unfold_more_rounded,
              size: 20,
              color: AppColors.primaryDark,
            ),
        ],
      ),
    );

    if (!canPick || onTap == null) return child;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: child,
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final NutritionLoaded state;
  final VoidCallback onAddFood;

  const _HeroBanner({
    required this.state,
    required this.onAddFood,
  });

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMM yyyy', 'id');
    final todayStr = df.format(state.today);
    final isIbu = state.mode == NutritionMode.ibu;
    final isMenyusui = state.mode == NutritionMode.menyusui;

    final String title;
    final String subjectName;
    final String contextText;
    final String initial;

    if (isIbu) {
      final p = state.selectedPregnancy;
      title = 'Pemantauan Nutrisi Ibu Hamil';
      subjectName = (p != null && p.motherName.isNotEmpty)
          ? p.motherName
          : 'Ibu Hamil';
      final daysRem = p != null ? (p.ageInDays % 7) : 0;
      contextText = p != null
          ? 'Usia kehamilan ${p.ageInWeeks} minggu $daysRem hari · Trimester ${p.trimester} · HPL ${df.format(p.dueDate)}'
          : 'Kehamilan belum dipilih';
      initial = subjectName.isNotEmpty ? subjectName[0].toUpperCase() : 'I';
    } else if (isMenyusui) {
      final c = state.selectedChild;
      final months = state.childAgeMonths ?? c?.ageInMonths ?? 0;
      title = 'Pemantauan Nutrisi Ibu Menyusui';
      subjectName = c != null ? 'Ibu dari ${c.name}' : 'Ibu Menyusui';
      contextText =
          'Bayi usia $months bulan (0-5 bulan) · Catatan fokus pada asupan ibu menyusui, ASI tidak dihitung';
      initial = c != null && c.name.isNotEmpty ? c.name[0].toUpperCase() : 'M';
    } else {
      final c = state.selectedChild;
      final months = state.childAgeMonths ?? c?.ageInMonths ?? 0;
      title = 'Pemantauan Nutrisi Anak';
      subjectName = c?.name ?? 'Anak';
      contextText = c != null
          ? 'Usia $months bulan · ${c.gender == 'female' ? 'Perempuan' : 'Laki-laki'}'
          : 'Profil anak belum dipilih';
      initial = subjectName.isNotEmpty ? subjectName[0].toUpperCase() : 'A';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDeep, AppColors.primaryMedium],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: AppColors.primaryDeep,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Hari ini: $todayStr',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subjectName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      contextText,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.88),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isIbu && state.selectedPregnancy != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _HeroStatBox(
                    label: 'Usia kehamilan',
                    value:
                        '${state.selectedPregnancy!.ageInWeeks} mgg ${state.selectedPregnancy!.ageInDays % 7} hr',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _HeroStatBox(
                    label: 'Tahap kehamilan',
                    value: 'Trimester ${state.selectedPregnancy!.trimester}',
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: state.activeSubjectId != null ? onAddFood : null,
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
              label: Text(
                'Catat makanan',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDeep,
                disabledBackgroundColor: Colors.white54,
                disabledForegroundColor: AppColors.textSecondary,
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStatBox extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStatBox({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
