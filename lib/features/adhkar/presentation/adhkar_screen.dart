import 'package:flutter/material.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_screen_header.dart';

enum _AdhkarPeriod { morning, evening }

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  _AdhkarPeriod _period = _AdhkarPeriod.morning;
  final Map<String, int> _counts = <String, int>{};

  List<_AdhkarEntry> get _entries => _allEntries
      .where((_AdhkarEntry entry) => entry.isAvailableFor(_period))
      .toList(growable: false);

  int get _goal => _entries.fold<int>(
    0,
    (int sum, _AdhkarEntry entry) => sum + entry.repetitionsFor(_period),
  );

  int get _completed => _entries.fold<int>(
    0,
    (int sum, _AdhkarEntry entry) =>
        sum + (_counts['${_period.name}:${entry.id}'] ?? 0),
  );

  void _increment(_AdhkarEntry entry) {
    final String key = '${_period.name}:${entry.id}';
    final int current = _counts[key] ?? 0;
    if (current >= entry.repetitionsFor(_period)) return;
    setState(() => _counts[key] = current + 1);
  }

  void _reset() {
    setState(() {
      for (final _AdhkarEntry entry in _entries) {
        _counts.remove('${_period.name}:${entry.id}');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnglish = AppLanguage.isEnglish(context.l10n.localeName);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppScreenHeader(
              leading: const HeaderBackButton(),
              title: context.l10n.duasAndAdhkar,
              showDivider: false,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: <Widget>[
                  _PeriodSelector(
                    selected: _period,
                    onChanged: (_AdhkarPeriod period) {
                      setState(() => _period = period);
                    },
                  ),
                  const SizedBox(height: 14),
                  _ProgressCard(
                    completed: _completed,
                    goal: _goal,
                    onReset: _completed == 0 ? null : _reset,
                  ),
                  const SizedBox(height: 16),
                  for (final _AdhkarEntry entry in _entries) ...<Widget>[
                    _AdhkarCard(
                      entry: entry,
                      period: _period,
                      isEnglish: isEnglish,
                      completed: _counts['${_period.name}:${entry.id}'] ?? 0,
                      onTap: () => _increment(entry),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.selected, required this.onChanged});

  final _AdhkarPeriod selected;
  final ValueChanged<_AdhkarPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.pillGray,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: <Widget>[
          _PeriodOption(
            label: context.l10n.morning,
            icon: Icons.wb_sunny_outlined,
            isSelected: selected == _AdhkarPeriod.morning,
            onTap: () => onChanged(_AdhkarPeriod.morning),
          ),
          _PeriodOption(
            label: context.l10n.evening,
            icon: Icons.nights_stay_outlined,
            isSelected: selected == _AdhkarPeriod.evening,
            onTap: () => onChanged(_AdhkarPeriod.evening),
          ),
        ],
      ),
    );
  }
}

class _PeriodOption extends StatelessWidget {
  const _PeriodOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: isSelected ? AppColors.darkGreen : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: 17,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.completed,
    required this.goal,
    required this.onReset,
  });

  final int completed;
  final int goal;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.accentGreen, AppColors.darkGreen],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.auto_awesome_outlined,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  context.l10n.adhkarProgressTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: onReset,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white.withValues(alpha: 0.9),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(40, 34),
                ),
                child: Text(context.l10n.adhkarReset),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            context.l10n.adhkarProgressCount(completed, goal),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: goal == 0 ? 0 : completed / goal,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.lightMint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdhkarCard extends StatelessWidget {
  const _AdhkarCard({
    required this.entry,
    required this.period,
    required this.isEnglish,
    required this.completed,
    required this.onTap,
  });

  final _AdhkarEntry entry;
  final _AdhkarPeriod period;
  final bool isEnglish;
  final int completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String title = entry.titleFor(period, isEnglish);
    final String arabicText = entry.arabicFor(period);
    final String meaning = entry.meaningFor(period);
    final int repetitions = entry.repetitionsFor(period);
    final bool isDone = completed >= repetitions;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.darkGreen.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${repetitions}×',
                  style: const TextStyle(
                    color: AppColors.accentGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              arabicText,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 18,
                height: 1.9,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (isEnglish) ...<Widget>[
            const SizedBox(height: 9),
            Text(
              meaning,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.55,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${context.l10n.adhkarSource}: ${entry.source}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: context.l10n.adhkarTapToCount,
                child: InkWell(
                  onTap: isDone ? null : onTap,
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isDone ? AppColors.darkGreen : AppColors.mintSoft,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          isDone ? Icons.check_rounded : Icons.add_rounded,
                          size: 15,
                          color: isDone ? Colors.white : AppColors.accentGreen,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isDone
                              ? context.l10n.adhkarAllDone
                              : '$completed / $repetitions',
                          style: TextStyle(
                            color: isDone
                                ? Colors.white
                                : AppColors.accentGreen,
                            fontSize: 10.5,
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
        ],
      ),
    );
  }
}

class _AdhkarEntry {
  const _AdhkarEntry({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.morningArabicText,
    required this.meaningEn,
    required this.source,
    required this.repetitions,
    this.eveningArabicText,
    this.eveningMeaningEn,
    this.eveningTitleEn,
    this.eveningTitleAr,
    this.eveningRepetitions,
    this.morningOnly = false,
    this.eveningOnly = false,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String? eveningTitleEn;
  final String? eveningTitleAr;
  final String morningArabicText;
  final String? eveningArabicText;
  final String meaningEn;
  final String? eveningMeaningEn;
  final String source;
  final int repetitions;
  final int? eveningRepetitions;
  final bool morningOnly;
  final bool eveningOnly;

  bool isAvailableFor(_AdhkarPeriod period) =>
      period == _AdhkarPeriod.morning ? !eveningOnly : !morningOnly;

  String titleFor(_AdhkarPeriod period, bool isEnglish) {
    if (period == _AdhkarPeriod.evening) {
      final String? eveningTitle = isEnglish ? eveningTitleEn : eveningTitleAr;
      if (eveningTitle != null) return eveningTitle;
    }
    return isEnglish ? titleEn : titleAr;
  }

  String arabicFor(_AdhkarPeriod period) => period == _AdhkarPeriod.evening
      ? eveningArabicText ?? morningArabicText
      : morningArabicText;

  String meaningFor(_AdhkarPeriod period) => period == _AdhkarPeriod.evening
      ? eveningMeaningEn ?? meaningEn
      : meaningEn;

  int repetitionsFor(_AdhkarPeriod period) => period == _AdhkarPeriod.evening
      ? eveningRepetitions ?? repetitions
      : repetitions;
}

// Complete morning/evening chapter from Hisn al-Muslim (75a–98).
// The period-specific forms and counts are kept separate where the source
// distinguishes morning from evening.
const List<_AdhkarEntry> _allEntries = <_AdhkarEntry>[
  _AdhkarEntry(
    id: 'praise-and-salawat',
    titleEn: 'Praise and blessings upon the Prophet',
    titleAr: 'الحمد والصلاة على النبي',
    morningArabicText:
        'الْحَمْدُ لِلَّهِ وَحْدَهُ، وَالصَّلَاةُ وَالسَّلَامُ عَلَى مَنْ لَا نَبِيَّ بَعْدَهُ',
    meaningEn:
        'All praise is for Allah alone, and peace and blessings be upon the one after whom there is no prophet.',
    source: 'Hisn al-Muslim 75a; Sunan Abi Dawud 3667',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'ayat-al-kursi',
    titleEn: 'Ayat al-Kursi',
    titleAr: 'آية الكرسي',
    morningArabicText:
        'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ\n\n'
        'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
    meaningEn:
        'Allah—there is no deity except Him, the Ever-Living, the Sustainer of all. (Qur’an 2:255)',
    source: 'Qur’an 2:255; Hisn al-Muslim 75',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'three-quls',
    titleEn: 'The three protective surahs',
    titleAr: 'سور الإخلاص والفلق والناس',
    morningArabicText:
        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\n'
        'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ\n\n'
        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\n'
        'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِنْ شَرِّ مَا خَلَقَ ۝ وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ\n\n'
        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\n'
        'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ',
    meaningEn:
        'Recite Surah Al-Ikhlas, Al-Falaq, and An-Nas. Each surah is included once per round.',
    source: 'Qur’an 112–114; Hisn al-Muslim 76; Sunan Abi Dawud 5082',
    repetitions: 3,
  ),
  _AdhkarEntry(
    id: 'dominion',
    titleEn: 'We have entered the morning',
    titleAr: 'أصبحنا وأصبح الملك لله',
    eveningTitleEn: 'We have entered the evening',
    eveningTitleAr: 'أمسينا وأمسى الملك لله',
    morningArabicText:
        'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ. رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ. رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ.',
    eveningArabicText:
        'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ. رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا. رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ.',
    meaningEn:
        'We and all dominion have entered the morning belonging to Allah. I ask You for the good of this day and what follows it, and seek refuge from its evil, laziness, frail old age, and the punishments of the Fire and the grave.',
    eveningMeaningEn:
        'We and all dominion have entered the evening belonging to Allah. I ask You for the good of this night and what follows it, and seek refuge from its evil, laziness, frail old age, and the punishments of the Fire and the grave.',
    source: 'Hisn al-Muslim 77',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'bika',
    titleEn: 'By You we enter the morning',
    titleAr: 'اللهم بك أصبحنا',
    eveningTitleEn: 'By You we enter the evening',
    eveningTitleAr: 'اللهم بك أمسينا',
    morningArabicText:
        'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ',
    eveningArabicText:
        'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
    meaningEn:
        'O Allah, by You we enter the morning and evening, by You we live and die, and to You is the resurrection.',
    eveningMeaningEn:
        'O Allah, by You we enter the evening and morning, by You we live and die, and to You is our return.',
    source: 'Hisn al-Muslim 78',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'sayyid-istighfar',
    titleEn: 'The chief supplication for forgiveness',
    titleAr: 'سيد الاستغفار',
    morningArabicText:
        'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    meaningEn:
        'O Allah, You are my Lord; none has the right to be worshipped except You. You created me and I am Your servant. I seek refuge in You from the evil I have done. I acknowledge Your blessings and my sin, so forgive me; none forgives sins except You.',
    source: 'Hisn al-Muslim 79',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'bearing-witness',
    titleEn: 'Calling creation to bear witness',
    titleAr: 'أُشهد الله وملائكته على التوحيد',
    morningArabicText:
        'اللَّهُمَّ إِنِّي أَصْبَحْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَٰهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ',
    eveningArabicText:
        'اللَّهُمَّ إِنِّي أَمْسَيْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَٰهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ',
    meaningEn:
        'O Allah, I call You, the bearers of Your Throne, Your angels, and all creation to witness that You are Allah alone, without partner, and that Muhammad is Your servant and Messenger.',
    source: 'Hisn al-Muslim 80',
    repetitions: 4,
  ),
  _AdhkarEntry(
    id: 'blessing-and-gratitude',
    titleEn: 'Acknowledging Allah’s blessings',
    titleAr: 'الإقرار بنعمة الله وشكره',
    morningArabicText:
        'اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ، فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
    eveningArabicText:
        'اللَّهُمَّ مَا أَمْسَى بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ، فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
    meaningEn:
        'O Allah, every blessing that has come to me or to any of Your creation this morning is from You alone. Yours is all praise and thanks.',
    eveningMeaningEn:
        'O Allah, every blessing that has come to me or to any of Your creation this evening is from You alone. Yours is all praise and thanks.',
    source: 'Hisn al-Muslim 81',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'wellbeing-body',
    titleEn: 'Asking for well-being',
    titleAr: 'سؤال العافية',
    morningArabicText:
        'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَٰهَ إِلَّا أَنْتَ. اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ، وَأَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَٰهَ إِلَّا أَنْتَ',
    meaningEn:
        'O Allah, grant well-being to my body, hearing, and sight. I seek refuge in You from disbelief, poverty, and the punishment of the grave.',
    source: 'Hisn al-Muslim 82',
    repetitions: 3,
  ),
  _AdhkarEntry(
    id: 'hasbiyallah',
    titleEn: 'Allah is sufficient for me',
    titleAr: 'حسبي الله لا إله إلا هو',
    morningArabicText:
        'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ، عَلَيْهِ تَوَكَّلْتُ، وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
    meaningEn:
        'Allah is sufficient for me. There is no deity except Him. In Him I place my trust, and He is the Lord of the Mighty Throne.',
    source: 'Hisn al-Muslim 83',
    repetitions: 7,
  ),
  _AdhkarEntry(
    id: 'afiyah',
    titleEn: 'Asking for pardon and protection',
    titleAr: 'سؤال العفو والعافية',
    morningArabicText:
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ وَمِنْ خَلْفِي وَعَنْ يَمِينِي وَعَنْ شِمَالِي وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي',
    meaningEn:
        'O Allah, I ask You for pardon and well-being in this life and the next, in my faith, worldly affairs, family, and wealth. Protect me from every direction.',
    source: 'Hisn al-Muslim 84',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'knower-unseen',
    titleEn: 'Seeking refuge from evil',
    titleAr: 'الاستعاذة من شر النفس والشيطان',
    morningArabicText:
        'اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ، فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ، وَأَنْ أَقْتَرِفَ عَلَىٰ نَفْسِي سُوءًا أَوْ أَجُرَّهُ إِلَىٰ مُسْلِمٍ',
    meaningEn:
        'O Allah, Knower of the unseen and seen, Creator of the heavens and earth, Lord and Master of all things: I seek refuge in You from the evil of myself and Satan, and from harming myself or another Muslim.',
    source: 'Hisn al-Muslim 85',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'bismillah-protection',
    titleEn: 'Protection in Allah’s name',
    titleAr: 'بسم الله الذي لا يضر مع اسمه شيء',
    morningArabicText:
        'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ',
    meaningEn:
        'In the name of Allah, with whose name nothing on earth or in heaven can cause harm. He is the All-Hearing, the All-Knowing.',
    source: 'Hisn al-Muslim 86',
    repetitions: 3,
  ),
  _AdhkarEntry(
    id: 'raditu',
    titleEn: 'Being pleased with Allah, Islam, and the Prophet',
    titleAr: 'رضيت بالله ربًا وبالإسلام دينًا',
    morningArabicText:
        'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
    meaningEn:
        'I am pleased with Allah as my Lord, Islam as my religion, and Muhammad as my Prophet.',
    source: 'Hisn al-Muslim 87',
    repetitions: 3,
  ),
  _AdhkarEntry(
    id: 'hayyu-qayyum',
    titleEn: 'Calling upon the Ever-Living',
    titleAr: 'يا حي يا قيوم برحمتك أستغيث',
    morningArabicText:
        'يَا حَيُّ يَا قَيُّومُ، بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَىٰ نَفْسِي طَرْفَةَ عَيْنٍ',
    meaningEn:
        'O Ever-Living, O Sustainer, by Your mercy I seek help. Set all my affairs right and do not leave me to myself even for a blink of an eye.',
    source: 'Hisn al-Muslim 88',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'good-day-night',
    titleEn: 'Asking for the good of this day',
    titleAr: 'سؤال خير اليوم',
    eveningTitleEn: 'Asking for the good of this night',
    eveningTitleAr: 'سؤال خير الليلة',
    morningArabicText:
        'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذَا الْيَوْمِ: فَتْحَهُ وَنَصْرَهُ وَنُورَهُ وَبَرَكَتَهُ وَهُدَاهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِيهِ وَشَرِّ مَا بَعْدَهُ',
    eveningArabicText:
        'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذِهِ اللَّيْلَةِ: فَتْحَهَا وَنَصْرَهَا وَنُورَهَا وَبَرَكَتَهَا وَهُدَاهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِيهَا وَشَرِّ مَا بَعْدَهَا',
    meaningEn:
        'We have entered the morning and all dominion belongs to Allah, Lord of all worlds. I ask You for this day’s goodness, its opening, help, light, blessing, and guidance, and seek refuge from its evil and what follows it.',
    eveningMeaningEn:
        'We have entered the evening and all dominion belongs to Allah, Lord of all worlds. I ask You for this night’s goodness, its opening, help, light, blessing, and guidance, and seek refuge from its evil and what follows it.',
    source: 'Hisn al-Muslim 89',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'fitrah',
    titleEn: 'Upon the natural way of Islam',
    titleAr: 'أصبحنا على فطرة الإسلام',
    eveningTitleEn: 'We end this day upon the natural way of Islam',
    eveningTitleAr: 'أمسينا على فطرة الإسلام',
    morningArabicText:
        'أَصْبَحْنَا عَلَىٰ فِطْرَةِ الْإِسْلَامِ، وَعَلَىٰ كَلِمَةِ الْإِخْلَاصِ، وَعَلَىٰ دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ، وَعَلَىٰ مِلَّةِ أَبِينَا إِبْرَاهِيمَ حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ',
    eveningArabicText:
        'أَمْسَيْنَا عَلَىٰ فِطْرَةِ الْإِسْلَامِ، وَعَلَىٰ كَلِمَةِ الْإِخْلَاصِ، وَعَلَىٰ دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ، وَعَلَىٰ مِلَّةِ أَبِينَا إِبْرَاهِيمَ حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ',
    meaningEn:
        'We have entered the morning upon Islam’s natural way, the word of sincerity, the religion of our Prophet Muhammad, and the way of Abraham, upright and devoted to Allah.',
    eveningMeaningEn:
        'We have entered the evening upon Islam’s natural way, the word of sincerity, the religion of our Prophet Muhammad, and the way of Abraham, upright and devoted to Allah.',
    source: 'Hisn al-Muslim 90',
    repetitions: 1,
  ),
  _AdhkarEntry(
    id: 'subhanallah-hamdihi',
    titleEn: 'Glory and praise be to Allah',
    titleAr: 'سبحان الله وبحمده',
    morningArabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    meaningEn: 'Glory is to Allah, and praise is to Him.',
    source: 'Hisn al-Muslim 91',
    repetitions: 100,
  ),
  _AdhkarEntry(
    id: 'tahlil-ten',
    titleEn: 'There is no deity but Allah',
    titleAr: 'لا إله إلا الله وحده لا شريك له',
    morningArabicText:
        'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
    meaningEn:
        'There is no deity but Allah alone, without partner. His is the dominion and praise, and He has power over all things.',
    source: 'Hisn al-Muslim 92',
    repetitions: 10,
  ),
  _AdhkarEntry(
    id: 'tahlil-hundred',
    titleEn: 'One hundred declarations of faith',
    titleAr: 'مئة مرة من التهليل',
    morningArabicText:
        'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
    meaningEn:
        'There is no deity but Allah alone, without partner. His is the dominion and praise, and He has power over all things.',
    source: 'Hisn al-Muslim 93',
    repetitions: 100,
    morningOnly: true,
  ),
  _AdhkarEntry(
    id: 'subhanallah-count-creation',
    titleEn: 'Praise equal to all creation',
    titleAr: 'سبحان الله عدد خلقه',
    morningArabicText:
        'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ',
    meaningEn:
        'Glory and praise be to Allah, as many times as His creation, as much as pleases Him, as heavy as His Throne, and as vast as the ink of His words.',
    source: 'Hisn al-Muslim 94',
    repetitions: 3,
    morningOnly: true,
  ),
  _AdhkarEntry(
    id: 'beneficial-knowledge',
    titleEn: 'Asking for beneficial provision',
    titleAr: 'سؤال العلم النافع والرزق الطيب',
    morningArabicText:
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
    meaningEn:
        'O Allah, I ask You for beneficial knowledge, good provision, and accepted deeds. (Recited after Fajr.)',
    source: 'Hisn al-Muslim 95',
    repetitions: 1,
    morningOnly: true,
  ),
  _AdhkarEntry(
    id: 'istighfar-day',
    titleEn: 'Seeking forgiveness and repenting',
    titleAr: 'أستغفر الله وأتوب إليه',
    morningArabicText: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
    meaningEn:
        'I seek Allah’s forgiveness and repent to Him. The narration says to recite this one hundred times during the day.',
    source: 'Hisn al-Muslim 96',
    repetitions: 100,
    morningOnly: true,
  ),
  _AdhkarEntry(
    id: 'perfect-words-protection',
    titleEn: 'Seeking refuge in Allah’s perfect words',
    titleAr: 'أعوذ بكلمات الله التامات',
    morningArabicText:
        'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
    meaningEn:
        'I seek refuge in the perfect words of Allah from the evil of what He created.',
    source: 'Hisn al-Muslim 97',
    repetitions: 3,
    eveningOnly: true,
  ),
  _AdhkarEntry(
    id: 'salawat-ten',
    titleEn: 'Blessings upon the Prophet',
    titleAr: 'الصلاة والسلام على النبي',
    morningArabicText: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَىٰ نَبِيِّنَا مُحَمَّدٍ',
    meaningEn:
        'O Allah, send Your blessings and peace upon our Prophet Muhammad.',
    source: 'Hisn al-Muslim 98',
    repetitions: 10,
  ),
];
