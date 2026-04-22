import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

class GpsService {
  static const platform = MethodChannel('gps_channel');

  static Future<Map> getSatellites() async {
    final result = await platform.invokeMethod('getSatellites');
    return Map.from(result);
  }
}

class LocationService {
  static Future<Position> getLocation() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  static Future<double> getAccuracy() async {
    final pos = await getLocation();
    return pos.accuracy;
  }
}