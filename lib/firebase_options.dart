// ⚠️  PLACEHOLDER — NOT a working Firebase configuration.
//
// This file exists only so the project compiles before Firebase is wired up.
// You MUST replace it by running (after `firebase login`):
//
//     flutterfire configure
//
// Select your newly created Firebase project and the **Android** platform.
// That command OVERWRITES this file with real values and also wires
// android/app/google-services.json + the Gradle plugins automatically.
//
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Web is not configured — run `flutterfire configure`.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'This platform is not configured — run `flutterfire configure`.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDW2TsixtJ-Im18TXkCoe0XAIuu8vIUYYI',
    appId: '1:1056114461056:android:f60d9cfbdd2c48b3ec1965',
    messagingSenderId: '1056114461056',
    projectId: 'childernbooksapp',
    storageBucket: 'childernbooksapp.firebasestorage.app',
  );

}