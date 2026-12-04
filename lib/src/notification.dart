import 'package:flutter/foundation.dart';

import '../assets_audio_player.dart';
import 'utils.dart';

typedef NotificationAction = void Function(AssetsAudioPlayer player);

class AndroidResDrawable {
  final String name;

  AndroidResDrawable({required this.name});
}

@immutable
class NotificationSettings {
  //region configs
  /// both android & ios
  final bool nextEnabled;

  /// both android & ios
  final bool playPauseEnabled;

  /// both android & ios
  final bool prevEnabled;

  /// both android & ios
  final bool seekBarEnabled;

  /// android only
  final bool stopEnabled;

  /// ios only — [Mbook][CarPlay] Lock screen / CarPlay-ийн "skip back" товч
  /// (MPRemoteCommandCenter.skipBackwardCommand). `null` үед идэвхгүй (хуучин үйлдэл).
  /// Skip товч идэвхтэй үед систем prev/next-ийн оронд эдгээрийг харуулдаг тул
  /// [prevEnabled]/[nextEnabled]-ийг `false` болгохыг зөвлөнө.
  final Duration? skipBackwardInterval;

  /// ios only — [Mbook][CarPlay] Lock screen / CarPlay-ийн "skip forward" товч
  /// (MPRemoteCommandCenter.skipForwardCommand). `null` үед идэвхгүй (хуучин үйлдэл).
  final Duration? skipForwardInterval;
  //endregion

  //region customizers
  /// null for default behavior
  final NotificationAction? customNextAction;

  /// null for default behavior
  final NotificationAction? customPlayPauseAction;

  /// null for default behavior
  final NotificationAction? customPrevAction;

  /// null for default behavior
  final NotificationAction? customStopAction;

  /// [Mbook][CarPlay] null үед `seekBy(-skipBackwardInterval)` (default behavior)
  final NotificationAction? customSkipBackwardAction;

  /// [Mbook][CarPlay] null үед `seekBy(skipForwardInterval)` (default behavior)
  final NotificationAction? customSkipForwardAction;

  //no custom action for stop

  //custom icon
  final AndroidResDrawable? customNextIcon;
  final AndroidResDrawable? customPreviousIcon;
  final AndroidResDrawable? customPlayIcon;
  final AndroidResDrawable? customPauseIcon;
  final AndroidResDrawable? customStopIcon;
  final AndroidResDrawable? customPrevIcon;

  //endregion

  const NotificationSettings({
    this.playPauseEnabled = true,
    this.nextEnabled = true,
    this.prevEnabled = true,
    this.stopEnabled = true,
    this.seekBarEnabled = true,
    this.skipBackwardInterval,
    this.skipForwardInterval,
    this.customNextAction,
    this.customPlayPauseAction,
    this.customPrevAction,
    this.customStopAction,
    this.customSkipBackwardAction,
    this.customSkipForwardAction,
    this.customNextIcon,
    this.customPauseIcon,
    this.customPlayIcon,
    this.customPreviousIcon,
    this.customStopIcon,
    this.customPrevIcon,
  });
}

void writeNotificationSettingsInto(
    Map<String, dynamic> params, NotificationSettings notificationSettings) {
  params['notif.settings.nextEnabled'] = notificationSettings.nextEnabled;
  params['notif.settings.stopEnabled'] = notificationSettings.stopEnabled;
  params['notif.settings.playPauseEnabled'] =
      notificationSettings.playPauseEnabled;
  params['notif.settings.prevEnabled'] = notificationSettings.prevEnabled;
  params['notif.settings.seekBarEnabled'] = notificationSettings.seekBarEnabled;

  // [Mbook][CarPlay] Секундээр (double). Байхгүй бол native тал skip товчийг идэвхгүй болгоно.
  params.addIfNotNull('notif.settings.skipBackwardInterval',
      _secondsOrNull(notificationSettings.skipBackwardInterval));
  params.addIfNotNull('notif.settings.skipForwardInterval',
      _secondsOrNull(notificationSettings.skipForwardInterval));

  params.addIfNotNull(
      'notif.settings.playIcon', notificationSettings.customPlayIcon?.name);
  params.addIfNotNull(
      'notif.settings.pauseIcon', notificationSettings.customPauseIcon?.name);
  params.addIfNotNull(
      'notif.settings.nextIcon', notificationSettings.customNextIcon?.name);
  params.addIfNotNull('notif.settings.previousIcon',
      notificationSettings.customPreviousIcon?.name);
  params.addIfNotNull(
      'notif.settings.stopIcon', notificationSettings.customStopIcon?.name);
}

/// [Mbook][CarPlay] `null` эсвэл 0-ээс бага/тэнцүү интервалыг илгээхгүй.
double? _secondsOrNull(Duration? interval) {
  if (interval == null || interval <= Duration.zero) return null;
  return interval.inMilliseconds / 1000.0;
}

class ClickedNotification {
  final String audioId;

  ClickedNotification({required this.audioId});
}

class ClickedNotificationWrapper {
  final ClickedNotification clickedNotification;
  bool handled = false;

  ClickedNotificationWrapper(this.clickedNotification);
}

typedef NotificationOpenAction = bool Function(
    ClickedNotification notification);
