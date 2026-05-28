import 'dart:developer';
import 'package:flutter/services.dart';

class NativeService {
  static const MethodChannel _channel = MethodChannel('com.lugembe.callnova/call_control');

  /// Checks if the app is currently the default dialer.
  static Future<bool> isDefaultDialer() async {
    try {
      final bool result = await _channel.invokeMethod('isDefaultDialer');
      return result;
    } on PlatformException catch (e) {
      log("Failed to check default dialer: '${e.message}'.");
      return false;
    }
  }

  /// Prompts the user to set the app as the default dialer.
  static Future<void> requestDefaultDialer() async {
    try {
      await _channel.invokeMethod('requestDefaultDialer');
    } on PlatformException catch (e) {
      log("Failed to request default dialer: '${e.message}'.");
    }
  }

  /// Checks if the Call Screening Role is held (Android 10+).
  static Future<bool> isCallScreeningRoleHeld() async {
    try {
      final bool result = await _channel.invokeMethod('isCallScreeningRoleHeld');
      return result;
    } on PlatformException catch (e) {
      log("Failed to check call screening role: '${e.message}'.");
      return false;
    }
  }

  /// Prompts the user to grant the Call Screening Role.
  static Future<void> requestCallScreeningRole() async {
    try {
      await _channel.invokeMethod('requestCallScreeningRole');
    } on PlatformException catch (e) {
      log("Failed to request call screening role: '${e.message}'.");
    }
  }
}
