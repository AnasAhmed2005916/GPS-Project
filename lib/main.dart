import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'gps_service.dart';

void main() {
  runApp(const MaterialApp(home: HomePage()));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double? lat, lng, accuracy;
  Map sats = {"gps": 0, "glonass": 0, "beidou": 0};

  double? offLat, offLng, offAccuracy;
  Map offSats = {"gps": 0, "glonass": 0, "beidou": 0};

  String mode = "Offline";

  @override
  void initState() {
    super.initState();
    loadOfflineData();
  }

  Future<void> loadOfflineData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      offLat = prefs.getDouble('lat');
      offLng = prefs.getDouble('lng');
      offAccuracy = prefs.getDouble('accuracy');
      offSats = {
        "gps": prefs.getInt('gps') ?? 0,
        "glonass": prefs.getInt('glonass') ?? 0,
        "beidou": prefs.getInt('beidou') ?? 0,
      };
    });
  }

  Future<void> saveCurrentToOffline() async {
    final prefs = await SharedPreferences.getInstance();
    if (lat != null) await prefs.setDouble('lat', lat!);
    if (lng != null) await prefs.setDouble('lng', lng!);
    if (accuracy != null) await prefs.setDouble('accuracy', accuracy!);
    await prefs.setInt('gps', sats["gps"] ?? 0);
    await prefs.setInt('glonass', sats["glonass"] ?? 0);
    await prefs.setInt('beidou', sats["beidou"] ?? 0);
  }

  Future<void> getData() async {
    setState(() => mode = "Getting...");
    await Permission.location.request();

    try {
      final position = await LocationService.getLocation();
      final currentSats = await GpsService.getSatellites();

      setState(() {
        lat = position.latitude;
        lng = position.longitude;
        accuracy = position.accuracy;
        sats = Map.from(currentSats);
        mode = "Online";
      });
    } catch (e) {
      setState(() => mode = "Error: $e");
    }
  }

  String getDistance() {
    if (lat == null || offLat == null) return "0.0";
    double distanceInMeters = Geolocator.distanceBetween(
      lat!,
      lng!,
      offLat!,
      offLng!,
    );
    return distanceInMeters.toStringAsFixed(2);
  }

  Widget dataSection(
    String title,
    double? lt,
    double? lg,
    double? acc,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
          Text("Lat: ${lt ?? 'N/A'}, Lon: ${lg ?? 'N/A'}"),
          Text("Accuracy: ${acc?.toStringAsFixed(1) ?? 'N/A'} m"),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("GPS Comparison"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            dataSection(
              "GPS Location (Online)",
              lat,
              lng,
              accuracy,
              Colors.green,
            ),

            dataSection(
              "Last Stored Location (Offline)",
              offLat,
              offLng,
              offAccuracy,
              Colors.red,
            ),

            const Divider(height: 30),

            Container(
              padding: const EdgeInsets.all(15),
              width: double.infinity,
              color: Colors.blueGrey.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Comparison",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Text("Distance between: ${getDistance()} meters"),
                  Text(
                    "Online Accuracy: ${accuracy?.toStringAsFixed(1) ?? '0.0'} m",
                  ),
                  Text(
                    "Offline Accuracy: ${offAccuracy?.toStringAsFixed(1) ?? '0.0'} m",
                  ),
                  if (accuracy != null && offAccuracy != null)
                    Row(
                      children: [
                        Icon(
                          accuracy! < offAccuracy!
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: Colors.green,
                        ),
                        const Text(" Online is more accurate"),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: getData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Get Current GPS"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await saveCurrentToOffline();
                      await loadOfflineData();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Store Current"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
