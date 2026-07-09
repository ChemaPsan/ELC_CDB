import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/calendar_record.dart';
import '../models/debt_record.dart';

abstract class ReminderNotificationService {
  Future<void> syncReminders({
    required List<DebtRecord> debts,
    required List<CalendarEventRecord> calendarEvents,
    required bool isEnglish,
  });
}

class NoopReminderNotificationService implements ReminderNotificationService {
  const NoopReminderNotificationService();

  @override
  Future<void> syncReminders({
    required List<DebtRecord> debts,
    required List<CalendarEventRecord> calendarEvents,
    required bool isEnglish,
  }) async {}
}

class LocalReminderNotificationService implements ReminderNotificationService {
  LocalReminderNotificationService();

  static const _receivableChannelId = 'cdb_receivable_due';
  static const _payableChannelId = 'cdb_payable_due';
  static const _calendarChannelId = 'cdb_calendar_events';
  static const _receivableChannelName = 'Cuentas por cobrar';
  static const _payableChannelName = 'Cuentas por pagar';
  static const _calendarChannelName = 'Agenda';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  @override
  Future<void> syncReminders({
    required List<DebtRecord> debts,
    required List<CalendarEventRecord> calendarEvents,
    required bool isEnglish,
  }) async {
    if (kIsWeb) return;

    await _ensureInitialized();
    await _plugin.cancelAll();

    final now = DateTime.now();
    for (final debt in debts) {
      if (debt.isSettled) continue;
      for (final charge in debt.charges) {
        final chargePending = debt.pendingAmountForCharge(charge.id);
        if (chargePending <= 0.00001) continue;

        for (final installment in charge.paymentPlan) {
          final scheduledAt = DateTime(
            installment.dueDate.year,
            installment.dueDate.month,
            installment.dueDate.day,
            10,
          );
          if (!scheduledAt.isAfter(now)) continue;

          await _scheduleDebtReminder(
            debt: debt,
            charge: charge,
            installment: installment,
            scheduledAt: scheduledAt,
            isEnglish: isEnglish,
          );
        }
      }
    }

    for (final event in calendarEvents) {
      if (!event.notificationEnabled) continue;
      final scheduledAt = event.notificationDateTime;
      if (!scheduledAt.isAfter(now)) continue;

      await _scheduleCalendarEventReminder(
        event: event,
        scheduledAt: scheduledAt,
        isEnglish: isEnglish,
      );
    }
  }

  Future<void> _ensureInitialized() async {
    if (_initialized || kIsWeb) return;

    tz.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: android,
        iOS: darwin,
        macOS: darwin,
      ),
    );

    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission();
    }

    _initialized = true;
  }

  Future<void> _scheduleDebtReminder({
    required DebtRecord debt,
    required DebtChargeRecord charge,
    required ScheduledPaymentRecord installment,
    required DateTime scheduledAt,
    required bool isEnglish,
  }) async {
    final isReceivable = debt.kind == DebtKind.receivable;
    final amount = installment.amount.toStringAsFixed(2);
    final title = _notificationTitle(
      isReceivable: isReceivable,
      isEnglish: isEnglish,
    );
    final body = _notificationBody(
      isReceivable: isReceivable,
      isEnglish: isEnglish,
      person: debt.person,
      concept: charge.concept,
      amount: amount,
    );

    await _plugin.zonedSchedule(
      id: _notificationId(debt.id, charge.id, installment.id),
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledAt, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          isReceivable ? _receivableChannelId : _payableChannelId,
          isReceivable ? _receivableChannelName : _payableChannelName,
          channelDescription: isReceivable
              ? 'Recordatorios de cuentas por cobrar.'
              : 'Recordatorios de cuentas por pagar.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> _scheduleCalendarEventReminder({
    required CalendarEventRecord event,
    required DateTime scheduledAt,
    required bool isEnglish,
  }) async {
    await _plugin.zonedSchedule(
      id: _stableId('calendar:${event.id}'),
      title: isEnglish ? 'Agenda event' : 'Evento de agenda',
      body: isEnglish
          ? 'You have an event today: ${event.title}'
          : 'Tienes un evento hoy: ${event.title}',
      scheduledDate: tz.TZDateTime.from(scheduledAt, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _calendarChannelId,
          _calendarChannelName,
          channelDescription: isEnglish
              ? 'Calendar event reminders.'
              : 'Recordatorios de eventos de agenda.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  int _notificationId(String debtId, String chargeId, String installmentId) {
    return _stableId('$debtId:$chargeId:$installmentId');
  }

  String _notificationTitle({
    required bool isReceivable,
    required bool isEnglish,
  }) {
    if (isEnglish) {
      return isReceivable ? 'Receivable due today' : 'Payable due today';
    }

    return isReceivable
        ? 'Cuenta por cobrar pendiente'
        : 'Cuenta por pagar pendiente';
  }

  String _notificationBody({
    required bool isReceivable,
    required bool isEnglish,
    required String person,
    required String concept,
    required String amount,
  }) {
    if (isEnglish) {
      return isReceivable
          ? '$person has a payment due for $amount: $concept.'
          : 'You have a payment due for $amount to $person: $concept.';
    }

    return isReceivable
        ? '$person debe pagar $amount por $concept.'
        : 'Debes pagar $amount a $person por $concept.';
  }

  int _stableId(String value) {
    var hash = 0;
    for (final codeUnit in value.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}
