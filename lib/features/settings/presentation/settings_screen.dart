import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_info.dart';
import '../../../core/l10n/app_copy.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/legal/app_legal.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/prayer/prayer_calc_method.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_toggle.dart';
import 'widgets/settings_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final copy = AppCopy(context.l10n);
    final l10n = copy.l10n;

    return Column(
      children: <Widget>[
        SafeArea(
          bottom: false,
          child: AppScreenHeader(
            leading: HeaderIconButton(
              icon: Icons.location_on_outlined,
              tooltip: l10n.changeCity,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.currentLocation),
            ),
            title: copy.cityFullName(state.city),
            titleColor: AppColors.textSecondary,
            titleSize: 12,
            actions: <Widget>[
              HeaderIconButton(
                icon: Icons.explore_outlined,
                tooltip: l10n.qiblaDirection,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.qibla),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            children: <Widget>[
              const _SettingsIntro(),
              const SizedBox(height: 22),
              _GroupLabel(
                label: l10n.prayerAndAlerts,
                icon: Icons.notifications_active_outlined,
              ),
              const SizedBox(height: 11),
              SettingsGroup(
                children: <Widget>[
                  SettingsTile(
                    icon: Icons.volume_up_outlined,
                    title: l10n.prayerNotifications,
                    subtitle: l10n.prayerNotificationsSubtitle,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.prayerNotifications),
                  ),
                  SettingsTile(
                    icon: Icons.calculate_outlined,
                    title: l10n.calculationMethod,
                    subtitle: l10n.calculationMethodSubtitle,
                    value: copy.calcMethod(state.calculationMethodEnum),
                    valuePill: true,
                    onTap: () async {
                      final String? picked = await showOptionPicker(
                        context,
                        title: l10n.calculationMethod,
                        options: copy.calcMethodLabels,
                        selected: copy.calcMethod(state.calculationMethodEnum),
                      );
                      if (picked == null) {
                        return;
                      }
                      final int index = copy.calcMethodLabels.indexOf(picked);
                      if (index >= 0) {
                        state.setCalculationMethodEnum(
                          PrayerCalcMethod.values[index],
                        );
                      }
                    },
                  ),
                  SettingsTile(
                    icon: Icons.event_note_outlined,
                    title: l10n.eventAlerts,
                    subtitle: l10n.eventAlertsSubtitle,
                    trailing: AppToggle(
                      value: state.eventAlerts,
                      onChanged: state.setEventAlerts,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _GroupLabel(
                label: l10n.locationAndWeather,
                icon: Icons.near_me_outlined,
              ),
              const SizedBox(height: 11),
              SettingsGroup(
                children: <Widget>[
                  SettingsTile(
                    icon: Icons.apartment_rounded,
                    title: l10n.currentCity,
                    subtitle: state.autoDetectLocation
                        ? l10n.currentCitySubtitleAuto
                        : l10n.currentCitySubtitleManual,
                    value: copy.cityName(state.city),
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.currentLocation),
                  ),
                  SettingsTile(
                    icon: Icons.gps_fixed_rounded,
                    title: l10n.useDeviceLocation,
                    subtitle: l10n.useDeviceLocationSubtitle,
                    trailing: AppToggle(
                      value: state.autoDetectLocation,
                      onChanged: (bool value) async {
                        await state.setAutoDetectLocation(value);
                        if (!context.mounted) {
                          return;
                        }
                        final next = AppCopy(context.l10n);
                        if (value && state.locationError != null) {
                          showAppMessage(
                            context,
                            next.locationFailure(state.locationError!),
                          );
                          return;
                        }
                        showAppMessage(
                          context,
                          value ? next.l10n.gpsEnabled : next.l10n.gpsManual,
                        );
                      },
                    ),
                  ),
                  SettingsTile(
                    icon: Icons.thermostat_rounded,
                    title: l10n.temperatureUnit,
                    subtitle: l10n.temperatureUnitSubtitle,
                    value: state.temperatureUnitLabelFor(copy),
                    valuePill: true,
                    onTap: () {
                      state.setUseFahrenheit(!state.useFahrenheit);
                      showAppMessage(
                        context,
                        context.l10n.unitAdopted(
                          state.temperatureUnitNameFor(AppCopy(context.l10n)),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _GroupLabel(
                label: l10n.appearance,
                icon: Icons.palette_outlined,
              ),
              const SizedBox(height: 11),
              SettingsGroup(
                children: <Widget>[
                  SettingsTile(
                    icon: Icons.calendar_view_month_outlined,
                    title: l10n.calendarDisplay,
                    subtitle: l10n.calendarDisplaySubtitle,
                    value: state.hijriView ? l10n.hijri : l10n.gregorian,
                    valuePill: true,
                    onTap: () {
                      state.setHijriView(!state.hijriView);
                      showAppMessage(
                        context,
                        state.hijriView
                            ? context.l10n.hijriAdopted
                            : context.l10n.gregorianAdopted,
                      );
                    },
                  ),
                  SettingsTile(
                    icon: Icons.translate_rounded,
                    title: l10n.language,
                    subtitle: l10n.languageSubtitle,
                    value: state.isEnglish
                        ? l10n.languageEnglish
                        : l10n.languageArabic,
                    onTap: () async {
                      final String? picked = await showOptionPicker(
                        context,
                        title: l10n.language,
                        options: <String>[
                          l10n.languageArabic,
                          l10n.languageEnglish,
                        ],
                        selected: state.isEnglish
                            ? l10n.languageEnglish
                            : l10n.languageArabic,
                      );
                      if (picked == null) {
                        return;
                      }
                      final bool english = picked == l10n.languageEnglish;
                      state.setLanguage(
                        english ? AppLanguage.english : AppLanguage.arabic,
                      );
                      if (!context.mounted) {
                        return;
                      }
                      final next = AppCopy.forCode(
                        english ? AppLanguage.english : AppLanguage.arabic,
                      );
                      showAppMessage(
                        context,
                        next.l10n.languageChanged(
                          english
                              ? next.l10n.languageEnglish
                              : next.l10n.languageArabic,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _GroupLabel(
                label: l10n.aboutSection,
                icon: Icons.info_outline_rounded,
              ),
              const SizedBox(height: 11),
              SettingsGroup(
                children: <Widget>[
                  SettingsTile(
                    icon: Icons.explore_rounded,
                    iconBackground: AppColors.primary,
                    iconForeground: AppColors.surface,
                    title: l10n.aboutApp,
                    subtitle: AppLegal.appName,
                    onTap: () => _showAbout(context),
                  ),
                  SettingsTile(
                    icon: Icons.shield_outlined,
                    title: l10n.privacyPolicy,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.privacyPolicy),
                  ),
                  SettingsTile(
                    icon: Icons.gavel_rounded,
                    title: l10n.terms,
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.terms),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const _ShareFriendsCard(),
              const SizedBox(height: 22),
              _GroupLabel(
                label: l10n.contactUs,
                icon: Icons.mail_outline_rounded,
              ),
              const SizedBox(height: 11),
              SettingsGroup(
                children: <Widget>[
                  SettingsTile(
                    icon: Icons.email_outlined,
                    title: AppLegal.supportEmail,
                    onTap: () => _openSupportEmail(context),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              const _VersionFooter(),
            ],
          ),
        ),
      ],
    );
  }

  static void _showAbout(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.aboutApp,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          '${AppLegal.appName}\n${l10n.appVersionLabel(AppLegal.appName, AppInfo.version)}\n\n'
          '${l10n.aboutBody}',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.8,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              l10n.ok,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

}

class _SettingsIntro extends StatelessWidget {
  const _SettingsIntro();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.settings,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.settingsIntro,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.pillGray,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.tune_rounded,
            size: 21,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

enum _ShareChannel { telegram, whatsapp, twitter, facebook }

class _ShareFriendsCard extends StatelessWidget {
  const _ShareFriendsCard();

  @override
  Widget build(BuildContext context) {
    final List<({String label, Color color, _ShareChannel channel})> channels =
        <({String label, Color color, _ShareChannel channel})>[
          (
            label: context.l10n.shareTelegram,
            color: const Color(0xFF299ED8),
            channel: _ShareChannel.telegram,
          ),
          (
            label: context.l10n.shareWhatsApp,
            color: const Color(0xFF087E64),
            channel: _ShareChannel.whatsapp,
          ),
          (
            label: context.l10n.shareTwitter,
            color: const Color(0xFF45A9E8),
            channel: _ShareChannel.twitter,
          ),
          (
            label: context.l10n.shareFacebook,
            color: const Color(0xFF3B5998),
            channel: _ShareChannel.facebook,
          ),
        ];
    final Iterable<({String label, Color color, _ShareChannel channel})>
    orderedChannels = Directionality.of(context) == TextDirection.rtl
        ? channels.reversed
        : channels;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Text(
            context.l10n.shareFriendsTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.shareFriendsHint,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: <Widget>[
              for (final ({String label, Color color, _ShareChannel channel})
                  item
                  in orderedChannels)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Semantics(
                      button: true,
                      label: item.label,
                      child: Material(
                        color: item.color,
                        borderRadius: BorderRadius.circular(9),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(9),
                          onTap: () => _shareTo(context, item.channel),
                          child: SizedBox(
                            height: 42,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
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
        ],
      ),
    );
  }
}

Future<void> _shareTo(BuildContext context, _ShareChannel channel) async {
  final String message = '${AppLegal.appName}\n${context.l10n.homeTagline}';
  final Uri appLink = Uri.parse(
    AppLegal.storeListingUrl ?? AppLegal.privacyPolicyUrl,
  );
  final Uri target = switch (channel) {
    _ShareChannel.telegram => Uri.https('t.me', '/share/url', <String, String>{
      'url': appLink.toString(),
      'text': message,
    }),
    _ShareChannel.whatsapp => Uri.https('wa.me', '/', <String, String>{
      'text': '$message\n$appLink',
    }),
    _ShareChannel.twitter => Uri.https(
      'twitter.com',
      '/intent/tweet',
      <String, String>{'text': message, 'url': appLink.toString()},
    ),
    _ShareChannel.facebook => Uri.https(
      'www.facebook.com',
      '/sharer/sharer.php',
      <String, String>{'u': appLink.toString(), 'quote': message},
    ),
  };

  try {
    if (await launchUrl(target, mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (_) {
    // Fall back to the operating system share sheet when the service is
    // unavailable on this device.
  }

  if (!context.mounted) return;
  final RenderObject? renderObject = context.findRenderObject();
  final Rect? shareOrigin = renderObject is RenderBox && renderObject.hasSize
      ? renderObject.localToGlobal(Offset.zero) & renderObject.size
      : null;
  await SharePlus.instance.share(
    ShareParams(
      title: context.l10n.shareFriendsTitle,
      text: message,
      uri: appLink,
      sharePositionOrigin: shareOrigin,
    ),
  );
}

Future<void> _openSupportEmail(BuildContext context) async {
  try {
    if (await launchUrl(Uri(scheme: 'mailto', path: AppLegal.supportEmail))) {
      return;
    }
  } catch (_) {
    // A mail app may not be configured on this device.
  }

  if (context.mounted) {
    showAppMessage(context, context.l10n.contactEmailUnavailable);
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 9),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _VersionFooter extends StatelessWidget {
  const _VersionFooter();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          context.l10n.appVersionLabel(AppLegal.appName, AppInfo.version),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          context.l10n.homeTagline,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
