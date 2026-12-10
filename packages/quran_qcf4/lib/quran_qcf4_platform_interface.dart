import 'dart:async';

import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'quran_qcf4_method_channel.dart';

abstract class QuranQcf4Platform extends PlatformInterface {
  QuranQcf4Platform() : super(token: _token);

  static final Object _token = Object();

  static QuranQcf4Platform _instance = MethodChannelQuranQcf4();

  static QuranQcf4Platform get instance => _instance;

  static set instance(QuranQcf4Platform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
