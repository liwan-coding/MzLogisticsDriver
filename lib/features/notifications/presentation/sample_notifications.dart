import '../../../shared/models/app_notification.dart';

const String kSampleNotificationIdPrefix = 'sample-notif-';

bool isSampleNotification(AppNotification item) =>
    item.id.startsWith(kSampleNotificationIdPrefix);

/// Temporary notifications for التنبيهات when the API list is empty.
List<AppNotification> sampleNotifications() {
  final now = DateTime.now().toUtc();
  String iso(DateTime value) => value.toIso8601String();

  return [
    AppNotification(
      id: '${kSampleNotificationIdPrefix}1',
      title: 'تعيين رحلة جديدة',
      body: 'تم تعيينك على الرحلة TRP-SAMPLE-2402 من صلالة إلى مسقط.',
      titleAr: 'تعيين رحلة جديدة',
      titleEn: 'New trip assigned',
      bodyAr: 'تم تعيينك على الرحلة TRP-SAMPLE-2402 من صلالة إلى مسقط.',
      bodyEn: 'You were assigned trip TRP-SAMPLE-2402 from Salalah to Muscat.',
      targetType: 'trip',
      targetId: '900002',
      createdAt: iso(now.subtract(const Duration(minutes: 25))),
    ),
    AppNotification(
      id: '${kSampleNotificationIdPrefix}2',
      title: 'تذكير بالمغادرة',
      body: 'موعد مغادرة الرحلة TRP-SAMPLE-2401 خلال ساعة.',
      titleAr: 'تذكير بالمغادرة',
      titleEn: 'Departure reminder',
      bodyAr: 'موعد مغادرة الرحلة TRP-SAMPLE-2401 خلال ساعة.',
      bodyEn: 'Trip TRP-SAMPLE-2401 departs within the hour.',
      targetType: 'trip',
      targetId: '900001',
      createdAt: iso(now.subtract(const Duration(hours: 2))),
    ),
    AppNotification(
      id: '${kSampleNotificationIdPrefix}3',
      title: 'تم تسليم الشحنة',
      body: 'تم تأكيد تسليم الرحلة TRP-SAMPLE-H101 بنجاح.',
      titleAr: 'تم تسليم الشحنة',
      titleEn: 'Delivery confirmed',
      bodyAr: 'تم تأكيد تسليم الرحلة TRP-SAMPLE-H101 بنجاح.',
      bodyEn: 'Delivery for trip TRP-SAMPLE-H101 was confirmed.',
      targetType: 'trip',
      targetId: '900101',
      readAt: iso(now.subtract(const Duration(hours: 5))),
      createdAt: iso(now.subtract(const Duration(hours: 6))),
    ),
    AppNotification(
      id: '${kSampleNotificationIdPrefix}4',
      title: 'تحديث النظام',
      body: 'تمت جدولة صيانة قصيرة الليلة. التطبيق سيعمل كالمعتاد.',
      titleAr: 'تحديث النظام',
      titleEn: 'System update',
      bodyAr: 'تمت جدولة صيانة قصيرة الليلة. التطبيق سيعمل كالمعتاد.',
      bodyEn:
          'A short maintenance window is scheduled tonight. The app will work as usual.',
      createdAt: iso(now.subtract(const Duration(days: 1))),
      readAt: iso(now.subtract(const Duration(hours: 20))),
    ),
  ];
}
