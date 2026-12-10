
import 'dart:async';

import 'quran_qcf4_platform_interface.dart';

export 'src/mushaf/mushaf_page_view.dart';
export 'src/qcf4/qcf_page.dart';

class QuranQcf4 {
  Future<String?> getPlatformVersion() {
    return QuranQcf4Platform.instance.getPlatformVersion();
  }
}
