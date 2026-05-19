// ignore_for_file: require_trailing_commas
// Copyright 2020, the Chromium project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// A class representing a message sent from Firebase Cloud Messaging.
class RemoteMessage {
  // ignore: public_member_api_docs
  const RemoteMessage({
    this.senderId,
    this.category,
    this.collapseKey,
    this.contentAvailable = false,
    this.data = const <String, dynamic>{},
    this.from,
    this.messageId,
    this.messageType,
    this.mutableContent = false,
    this.notification,
    this.sentTime,
    this.threadId,
    this.ttl,
  });

  /// Constructs a [RemoteMessage] from a raw Map.
  factory RemoteMessage.fromMap(Map<String, dynamic> map) {
    return RemoteMessage(
      senderId: map['senderId'],
      category: map['category'],
      collapseKey: map['collapseKey'],
      contentAvailable: map['contentAvailable'] ?? false,
      data:
          map['data'] == null
              ? <String, dynamic>{}
              : Map<String, dynamic>.from(map['data']),
      from: map['from'],
      // Note: using toString on messageId as it can be an int or string when being sent from native.
      messageId: map['messageId']?.toString(),
      messageType: map['messageType'],
      mutableContent: map['mutableContent'] ?? false,
      notification:
          map['notification'] == null
              ? null
              : RemoteNotification.fromMap(
                Map<String, dynamic>.from(map['notification']),
              ),
      // Note: using toString on sentTime as it can be an int or string when being sent from native.
      sentTime:
          map['sentTime'] == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(
                int.parse(map['sentTime'].toString()),
              ),
      threadId: map['threadId'],
      ttl: map['ttl'],
    );
  }

  /// Returns the [RemoteMessage] as a raw Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'senderId': senderId,
      'category': category,
      'collapseKey': collapseKey,
      'contentAvailable': contentAvailable,
      'data': data,
      'from': from,
      'messageId': messageId,
      'messageType': messageType,
      'mutableContent': mutableContent,
      'notification': notification?.toMap(),
      'sentTime': sentTime?.millisecondsSinceEpoch,
      'threadId': threadId,
      'ttl': ttl,
    };
  }

  /// The ID of the upstream sender location.
  final String? senderId;

  /// The iOS category this notification is assigned to.
  final String? category;

  /// The collapse key a message was sent with. Used to override existing messages with the same key.
  final String? collapseKey;

  /// Whether the iOS APNs message was configured as a background update notification.
  final bool contentAvailable;

  /// Any additional data sent with the message.
  final Map<String, dynamic> data;

  /// The topic name or message identifier.
  final String? from;

  /// A unique ID assigned to every message.
  final String? messageId;

  /// The message type of the message.
  final String? messageType;

  /// Whether the iOS APNs `mutable-content` property on the message was set
  /// allowing the app to modify the notification via app extensions.
  final bool mutableContent;

  /// Additional Notification data sent with the message.
  final RemoteNotification? notification;

  /// The time the message was sent, represented as a [DateTime].
  final DateTime? sentTime;

  /// An iOS app specific identifier used for notification grouping.
  final String? threadId;

  /// The time to live for the message in seconds.
  final int? ttl;
}

/// A class representing a notification which has been construted and sent to the
/// device via FCM.
///
/// This class can be accessed via a [RemoteMessage.notification].
class RemoteNotification {
  // ignore: public_member_api_docs
  const RemoteNotification({
    this.android,
    this.apple,
    this.web,
    this.title,
    this.titleLocArgs = const <String>[],
    this.titleLocKey,
    this.body,
    this.bodyLocArgs = const <String>[],
    this.bodyLocKey,
  });

  /// Constructs a [RemoteNotification] from a raw Map.
  factory RemoteNotification.fromMap(Map<String, dynamic> map) {
    return RemoteNotification(
      title: map['title'],
      titleLocArgs: _toList(map['titleLocArgs']),
      titleLocKey: map['titleLocKey'],
      body: map['body'],
      bodyLocArgs: _toList(map['bodyLocArgs']),
      bodyLocKey: map['bodyLocKey'],
      android:
          map['android'] != null
              ? AndroidNotification.fromMap(
                Map<String, dynamic>.from(map['android']),
              )
              : null,
      apple:
          map['apple'] != null
              ? AppleNotification.fromMap(
                Map<String, dynamic>.from(map['apple']),
              )
              : null,
      web:
          map['web'] != null
              ? WebNotification.fromMap(Map<String, dynamic>.from(map['web']))
              : null,
    );
  }

  /// Returns the [RemoteNotification] as a raw Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'titleLocArgs': titleLocArgs,
      'titleLocKey': titleLocKey,
      'body': body,
      'bodyLocArgs': bodyLocArgs,
      'bodyLocKey': bodyLocKey,
      'android': android?.toMap(),
      'apple': apple?.toMap(),
      'web': web?.toMap(),
    };
  }

  /// Android specific notification properties.
  final AndroidNotification? android;

  /// Apple specific notification properties.
  final AppleNotification? apple;

  /// Web specific notification properties.
  final WebNotification? web;

  /// The notification title.
  final String? title;

  /// Any arguments that should be formatted into the resource specified by titleLocKey.
  final List<String> titleLocArgs;

  /// The native localization key for the notification title.
  final String? titleLocKey;

  /// The notification body content.
  final String? body;

  /// Any arguments that should be formatted into the resource specified by bodyLocKey.
  final List<String> bodyLocArgs;

  /// The native localization key for the notification body content.
  final String? bodyLocKey;
}

/// Android specific properties of a [RemoteNotification].
///
/// This will only be populated if the current device is Android.
class AndroidNotification {
  // ignore: public_member_api_docs
  const AndroidNotification({
    this.channelId,
    this.clickAction,
    this.color,
    this.count,
    this.imageUrl,
    this.link,
    this.priority = AndroidNotificationPriority.defaultPriority,
    this.smallIcon,
    this.sound,
    this.ticker,
    this.tag,
    this.visibility = AndroidNotificationVisibility.private,
  });

  /// Constructs an [AndroidNotification] from a raw Map.
  factory AndroidNotification.fromMap(Map<String, dynamic> map) {
    return AndroidNotification(
      channelId: map['channelId'],
      clickAction: map['clickAction'],
      color: map['color'],
      count: map['count'],
      imageUrl: map['imageUrl'],
      link: map['link'],
      priority: convertToAndroidNotificationPriority(map['priority']),
      smallIcon: map['smallIcon'],
      sound: map['sound'],
      ticker: map['ticker'],
      tag: map['tag'],
      visibility: convertToAndroidNotificationVisibility(map['visibility']),
    );
  }

  /// Returns the [AndroidNotification] as a raw Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'channelId': channelId,
      'clickAction': clickAction,
      'color': color,
      'count': count,
      'imageUrl': imageUrl,
      'link': link,
      'priority': convertAndroidNotificationPriorityToInt(priority),
      'smallIcon': smallIcon,
      'sound': sound,
      'ticker': ticker,
      'tag': tag,
      'visibility': convertAndroidNotificationVisibilityToInt(visibility),
    };
  }

  /// The channel the notification is delivered on.
  final String? channelId;

  /// A spcific click action was defined for the notification.
  ///
  /// This property is not required to handle user interaction.
  final String? clickAction;

  /// The color of the notification.
  final String? color;

  /// The current notification count for the application.
  final int? count;

  /// The image URL for the notification.
  ///
  /// Will be `null` if the notification did not include an image.
  final String? imageUrl;

  // ignore: public_member_api_docs
  final String? link;

  /// The priority for the notifcation.
  ///
  /// This property only has impact on devices running Android 8.0 (API level 26) +.
  /// Later than this, they use the channel importance instead.
  final AndroidNotificationPriority priority;

  /// The resource file name of the small icon shown in the notification.
  final String? smallIcon;

  /// The resource file name of the sound used to alert users to the incoming notification.
  final String? sound;

  /// Ticker text for the notification, used for accessibility purposes.
  final String? ticker;

  /// The visibility level of the notification.
  final AndroidNotificationVisibility visibility;

  /// The tag of the notification.
  final String? tag;
}

/// Apple specific properties of a [RemoteNotification].
///
/// This will only be populated if the current device is Apple based (iOS/MacOS).
class AppleNotification {
  // ignore: public_member_api_docs
  const AppleNotification({
    this.badge,
    this.sound,
    this.imageUrl,
    this.subtitle,
    this.subtitleLocArgs = const <String>[],
    this.subtitleLocKey,
  });

  /// Constructs an [AppleNotification] from a raw Map.
  factory AppleNotification.fromMap(Map<String, dynamic> map) {
    return AppleNotification(
      badge: map['badge'],
      subtitle: map['subtitle'],
      subtitleLocArgs: _toList(map['subtitleLocArgs']),
      subtitleLocKey: map['subtitleLocKey'],
      imageUrl: map['imageUrl'],
      sound:
          map['sound'] == null
              ? null
              : AppleNotificationSound.fromMap(
                Map<String, dynamic>.from(map['sound']),
              ),
    );
  }

  /// Returns the [AppleNotification] as a raw Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'badge': badge,
      'subtitle': subtitle,
      'subtitleLocArgs': subtitleLocArgs,
      'subtitleLocKey': subtitleLocKey,
      'imageUrl': imageUrl,
      'sound': sound?.toMap(),
    };
  }

  /// The value which sets the application badge.
  final String? badge;

  /// Sound values for the incoming notification.
  final AppleNotificationSound? sound;

  /// The image URL for the notification.
  ///
  /// Will be `null` if the notification did not include an image.
  final String? imageUrl;

  /// Any subtile text on the notification.
  final String? subtitle;

  /// Any arguments that should be formatted into the resource specified by subtitleLocKey.
  final List<String> subtitleLocArgs;

  /// The native localization key for the notification subtitle.
  final String? subtitleLocKey;
}

/// Represents the sound property for [AppleNotification]
class AppleNotificationSound {
  // ignore: public_member_api_docs
  const AppleNotificationSound({
    this.critical = false,
    this.name,
    this.volume = 0,
  });

  /// Constructs an [AppleNotificationSound] from a raw Map.
  factory AppleNotificationSound.fromMap(Map<String, dynamic> map) {
    return AppleNotificationSound(
      critical: map['critical'] ?? false,
      name: map['name'],
      volume: map['volume'] ?? 0,
    );
  }

  /// Returns the [AppleNotificationSound] as a raw Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'critical': critical,
      'name': name,
      'volume': volume,
    };
  }

  /// Whether or not the notification sound was critical.
  final bool critical;

  /// The resource name of the sound played.
  final String? name;

  /// The volume of the sound.
  ///
  /// This value is a number between 0.0 & 1.0.
  final num volume;
}

// Utility to correctly cast lists
List<String> _toList(dynamic value) {
  if (value == null) {
    return <String>[];
  }

  return List<String>.from(value);
}

/// Web specific properties of a [RemoteNotification].
class WebNotification {
  const WebNotification({this.analyticsLabel, this.image, this.link});

  /// Constructs a [WebNotification] from a raw Map.
  factory WebNotification.fromMap(Map<String, dynamic> map) {
    return WebNotification(
      analyticsLabel: map['analyticsLabel'],
      image: map['image'],
      link: map['link'],
    );
  }

  /// Returns the [WebNotification] as a raw Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'analyticsLabel': analyticsLabel,
      'image': image,
      'link': link,
    };
  }

  /// Optional message label for custom analytics.
  final String? analyticsLabel;

  /// The image URL for the notification.
  ///
  /// Will be `null` if the notification did not include an image.
  final String? image;

  /// The url which is typically being navigated to when the notification is clicked.
  final String? link;
}

/// Defines a handler for incoming remote message payloads.
typedef BackgroundMessageHandler = Future<void> Function(RemoteMessage message);

/// An enum representing a notification setting for this app on the device.
enum AppleNotificationSetting {
  /// This setting is currently disabled by the user.
  disabled,

  /// This setting is currently enabled.
  enabled,

  /// This setting is not supported on this device.
  ///
  /// Usually this means that the iOS version required for this setting has not been met,
  /// or the platform is not Apple.
  notSupported,
}

/// An enum representing the show previews notification setting for this app on the device.
enum AppleShowPreviewSetting {
  /// Always show previews even if the device is currently locked.
  always,

  /// Never show previews.
  never,

  /// This setting is not supported on this device.
  ///
  /// Usually this means that the iOS version required for this setting (iOS 11+) has not been met,
  /// or the platform is not Apple.
  notSupported,

  /// Only show previews when the device is unlocked.
  whenAuthenticated,
}

/// Represents the current status of the platforms notification permissions.
enum AuthorizationStatus {
  /// The app is authorized to create notifications.
  authorized,

  /// The app is not authorized to create notifications.
  denied,

  /// The app user has not yet chosen whether to allow the application to create
  /// notifications. Usually this status is returned prior to the first call
  /// of [requestPermission].
  notDetermined,

  /// The app is currently authorized to post non-interrupting user notifications.
  provisional,
}

/// An enum representing a notification priority on Android.
///
/// Note; on devices which have channel support (Android 8.0 (API level 26) +),
/// this value will be ignored. Instead, the channel "importance" level is used.
enum AndroidNotificationPriority {
  /// The application small icon will not show up in the status bar, or alert the user. The notification
  /// will be in a collapsed state in the notification shade and placed at the bottom of the list.
  minimumPriority,

  /// The application small icon will show in the device status bar, however the notification will
  /// not alert the user (no sound or vibration). The notification will show in it's expanded state
  /// when the notification shade is pulled down.
  lowPriority,

  /// When a notification is received, the device smallIcon will appear in the notification shade.
  /// When the user pulls down the notification shade, the content of the notification will be shown
  /// in it's expanded state.
  defaultPriority,

  /// Notifications will appear on-top of applications, allowing direct interaction without pulling
  /// own the notification shade. This level is used for urgent notifications, such as
  /// incoming phone calls, messages etc, which require immediate attention.
  highPriority,

  /// The highest priority level a notification can be set to.
  maximumPriority,
}

/// An enum representing the visibility level of a notification on Android.
enum AndroidNotificationVisibility {
  /// Do not reveal any part of this notification on a secure lock-screen.
  secret,

  /// Show this notification on all lock-screens, but conceal sensitive or private information on secure lock-screens.
  private,

  /// Show this notification in its entirety on all lock-screens.
  public,
}

/// Converts an [int] into it's [AndroidNotificationPriority] representation.
AndroidNotificationPriority convertToAndroidNotificationPriority(
  int? priority,
) {
  switch (priority) {
    case -2:
      return AndroidNotificationPriority.minimumPriority;
    case -1:
      return AndroidNotificationPriority.lowPriority;
    case 0:
      return AndroidNotificationPriority.defaultPriority;
    case 1:
      return AndroidNotificationPriority.highPriority;
    case 2:
      return AndroidNotificationPriority.maximumPriority;
    default:
      return AndroidNotificationPriority.defaultPriority;
  }
}

/// Converts an [AndroidNotificationPriority] into it's [int] representation.
int convertAndroidNotificationPriorityToInt(
  AndroidNotificationPriority? priority,
) {
  switch (priority) {
    case AndroidNotificationPriority.minimumPriority:
      return -2;
    case AndroidNotificationPriority.lowPriority:
      return -1;
    case AndroidNotificationPriority.defaultPriority:
      return 0;
    case AndroidNotificationPriority.highPriority:
      return 1;
    case AndroidNotificationPriority.maximumPriority:
      return 2;
    default:
      return 0;
  }
}

/// Converts an [int] into it's [AndroidNotificationVisibility] representation.
AndroidNotificationVisibility convertToAndroidNotificationVisibility(
  int? visibility,
) {
  switch (visibility) {
    case -1:
      return AndroidNotificationVisibility.secret;
    case 0:
      return AndroidNotificationVisibility.private;
    case 1:
      return AndroidNotificationVisibility.public;
    default:
      return AndroidNotificationVisibility.private;
  }
}

/// Converts an [AndroidNotificationVisibility] into it's [int] representation.
int convertAndroidNotificationVisibilityToInt(
  AndroidNotificationVisibility? visibility,
) {
  switch (visibility) {
    case AndroidNotificationVisibility.secret:
      return -1;
    case AndroidNotificationVisibility.private:
      return 0;
    case AndroidNotificationVisibility.public:
      return 1;
    default:
      return 0;
  }
}

/// Converts an [int] into it's [AuthorizationStatus] representation.
AuthorizationStatus convertToAuthorizationStatus(int? status) {
  // Can be null on unsupported platforms, e.g. iOS < 10.
  if (status == null) {
    return AuthorizationStatus.notDetermined;
  }
  switch (status) {
    case -1:
      return AuthorizationStatus.notDetermined;
    case 0:
      return AuthorizationStatus.denied;
    case 1:
      return AuthorizationStatus.authorized;
    case 2:
      return AuthorizationStatus.provisional;
    default:
      return AuthorizationStatus.notDetermined;
  }
}

/// Converts an [int] into it's [AppleNotificationSetting] representation.
AppleNotificationSetting convertToAppleNotificationSetting(int? status) {
  // Can be null on unsupported platforms, e.g. iOS < 10.
  if (status == null) {
    return AppleNotificationSetting.notSupported;
  }
  switch (status) {
    case -1:
      return AppleNotificationSetting.notSupported;
    case 0:
      return AppleNotificationSetting.disabled;
    case 1:
      return AppleNotificationSetting.enabled;
    default:
      return AppleNotificationSetting.notSupported;
  }
}

/// Converts an [int] into its [AppleShowPreviewSetting] representation.
AppleShowPreviewSetting convertToAppleShowPreviewSetting(int? status) {
  switch (status) {
    case -1:
      return AppleShowPreviewSetting.notSupported;
    case 0:
      return AppleShowPreviewSetting.never;
    case 1:
      return AppleShowPreviewSetting.always;
    case 2:
      return AppleShowPreviewSetting.whenAuthenticated;
    default:
      return AppleShowPreviewSetting.notSupported;
  }
}

/// Converts a [Map] into it's [NotificationSettings] representation.
NotificationSettings convertToNotificationSettings(Map<String, int> map) {
  return NotificationSettings(
    authorizationStatus: convertToAuthorizationStatus(
      map['authorizationStatus'],
    ),
    timeSensitive: convertToAppleNotificationSetting(map['timeSensitive']),
    criticalAlert: convertToAppleNotificationSetting(map['criticalAlert']),
    alert: convertToAppleNotificationSetting(map['alert']),
    announcement: convertToAppleNotificationSetting(map['announcement']),
    badge: convertToAppleNotificationSetting(map['badge']),
    carPlay: convertToAppleNotificationSetting(map['carPlay']),
    lockScreen: convertToAppleNotificationSetting(map['lockScreen']),
    notificationCenter: convertToAppleNotificationSetting(
      map['notificationCenter'],
    ),
    showPreviews: convertToAppleShowPreviewSetting(map['showPreviews']),
    sound: convertToAppleNotificationSetting(map['sound']),
  );
}

// Default [NotificationSettings] for platforms which do not require permissions
const NotificationSettings defaultNotificationSettings = NotificationSettings(
  authorizationStatus: AuthorizationStatus.authorized,
  alert: AppleNotificationSetting.notSupported,
  announcement: AppleNotificationSetting.notSupported,
  badge: AppleNotificationSetting.notSupported,
  carPlay: AppleNotificationSetting.notSupported,
  lockScreen: AppleNotificationSetting.notSupported,
  notificationCenter: AppleNotificationSetting.notSupported,
  showPreviews: AppleShowPreviewSetting.notSupported,
  sound: AppleNotificationSetting.notSupported,
  timeSensitive: AppleNotificationSetting.notSupported,
  criticalAlert: AppleNotificationSetting.notSupported,
);

class NotificationSettings {
  // ignore: public_member_api_docs
  const NotificationSettings({
    required this.alert,
    required this.announcement,
    required this.authorizationStatus,
    required this.badge,
    required this.carPlay,
    required this.lockScreen,
    required this.notificationCenter,
    required this.showPreviews,
    required this.timeSensitive,
    required this.criticalAlert,
    required this.sound,
  });

  /// Whether or not messages containing a notification will alert the user.
  ///
  /// Apple devices only.
  final AppleNotificationSetting alert;

  /// Whether or not messages containing a notification be announced to the user
  /// via 3rd party services such as Siri.
  ///
  /// Apple devices only.
  final AppleNotificationSetting announcement;

  /// The overall notification authorization status for the user.
  final AuthorizationStatus authorizationStatus;

  /// The setting that indicates the system treats the notification as time-sensitive.
  ///
  /// Apple devices only.
  final AppleNotificationSetting timeSensitive;

  /// Whether or not "critical alerts" are permitted, i.e., alerts that will be
  /// shown as highest priority, overriding the phone's focus and mute settings.
  ///
  /// Apple devices only.
  final AppleNotificationSetting criticalAlert;

  /// Whether or not messages containing a notification can update the application badge.
  ///
  /// Apple devices only.
  final AppleNotificationSetting badge;

  /// Whether or not messages containing a notification will be displayed in a
  /// CarPlay environment.
  ///
  /// Apple devices only.
  final AppleNotificationSetting carPlay;

  /// Whether or not messages containing a notification will be displayed on the
  /// device lock screen.
  ///
  /// Apple devices only.
  final AppleNotificationSetting lockScreen;

  /// Whether or not messages containing a notification will be displayed in the
  /// device notification center.
  ///
  /// Apple devices only.
  final AppleNotificationSetting notificationCenter;

  /// Whether or not messages containing a notification can displayed a previewed
  /// version to users.
  ///
  /// Apple devices only.
  final AppleShowPreviewSetting showPreviews;

  /// Whether or not messages containing a notification will trigger a sound.
  ///
  /// Apple devices only.
  final AppleNotificationSetting sound;
}
