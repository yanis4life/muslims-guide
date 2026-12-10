import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'quran_qcf4_platform_interface.dart';

class MethodChannelQuranQcf4 extends QuranQcf4Platform {
  @visibleForTesting
  final methodChannel = const MethodChannel('quran_qcf4');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
