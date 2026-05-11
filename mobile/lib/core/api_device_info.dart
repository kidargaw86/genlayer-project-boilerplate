import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// JSON payload sent as `device_info` on address create / update / delete.
Future<Map<String, dynamic>> buildApiDeviceInfoPayload() async {
  final package = await PackageInfo.fromPlatform();
  final out = <String, dynamic>{
    'platform': Platform.operatingSystem,
    'app_version': '${package.version}+${package.buildNumber}',
  };

  final plugin = DeviceInfoPlugin();
  if (Platform.isAndroid) {
    final a = await plugin.androidInfo;
    out['manufacturer'] = a.manufacturer;
    out['model'] = a.model;
    out['os_version'] = 'Android ${a.version.release}';
  } else if (Platform.isIOS) {
    final i = await plugin.iosInfo;
    out['device_name'] = i.name;
    out['model'] = i.utsname.machine;
    out['os_version'] = 'iOS ${i.systemVersion}';
  }

  return out;
}
