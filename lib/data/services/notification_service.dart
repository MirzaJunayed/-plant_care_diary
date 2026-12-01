// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'package:flutter/foundation.dart';

class NotificationService {
  // Request Chrome notification permission
  static Future<bool> requestPermission() async {
    try {
      final permission = await html.Notification.requestPermission();
      return permission == 'granted';
    } catch (e) {
      debugPrint('Notification permission error: $e');
      return false;
    }
  }

  // Check permission
  static bool get isPermissionGranted {
    return html.Notification.permission == 'granted';
  }

  // Display notification
  static void showNotification({
    required String title,
    required String body,
  }) {
    if (!isPermissionGranted) {
      debugPrint('Notification permission not granted.');
      return;
    }

    try {
      html.Notification(
        title,
        body: body,
      );
    } catch (e) {
      debugPrint('Notification error: $e');
    }
  }

  // Watering reminder
  static void showWateringReminder(String plantName) {
    showNotification(
      title: 'Plant Care Reminder 🌱',
      body: 'It is time to water your $plantName!',
    );
  }

  // Watering confirmation
  static void showWateringConfirmation(String plantName) {
    showNotification(
      title: 'Plant Watered! 💧',
      body: '$plantName has been marked as watered.',
    );
  }
}
