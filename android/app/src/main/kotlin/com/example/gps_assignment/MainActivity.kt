package com.example.gps_assignment

import android.content.Context
import android.location.GnssStatus
import android.location.LocationManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "gps_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->

                if (call.method == "getSatellites") {

                    val locationManager =
                        getSystemService(Context.LOCATION_SERVICE) as LocationManager

                    var called = false

                    val callback = object : GnssStatus.Callback() {
                        override fun onSatelliteStatusChanged(status: GnssStatus) {

                            if (called) return
                            called = true

                            var gps = 0
                            var glonass = 0
                            var beidou = 0

                            for (i in 0 until status.satelliteCount) {
                                when (status.getConstellationType(i)) {
                                    GnssStatus.CONSTELLATION_GPS -> gps++
                                    GnssStatus.CONSTELLATION_GLONASS -> glonass++
                                    GnssStatus.CONSTELLATION_BEIDOU -> beidou++
                                }
                            }

                            locationManager.unregisterGnssStatusCallback(this)

                            result.success(
                                hashMapOf(
                                    "gps" to gps,
                                    "glonass" to glonass,
                                    "beidou" to beidou
                                )
                            )
                        }
                    }

                    locationManager.registerGnssStatusCallback(callback)

                    // ⛔ مهم جداً: timeout عشان لو مفيش satellites
                    Handler(Looper.getMainLooper()).postDelayed({
                        if (!called) {
                            locationManager.unregisterGnssStatusCallback(callback)

                            result.success(
                                hashMapOf(
                                    "gps" to 0,
                                    "glonass" to 0,
                                    "beidou" to 0
                                )
                            )
                        }
                    }, 5000)
                }
            }
    }
}