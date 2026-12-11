package com.example.almova_mobile

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "id.almova.mobile/native_device"
    private val REQ_LOCATION = 1001
    private val REQ_NOTIFICATION = 1002
    private val NOTIF_CHANNEL_ID = "almova_trip_updates"

    private var pendingLocationResult: MethodChannel.Result? = null
    private var pendingNotifResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        createNotificationChannel()

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestLocationAndGetCoords" -> {
                    handleRequestLocation(result)
                }
                "requestNotificationPermission" -> {
                    val title = call.argument<String>("title") ?: "ALMOVA — Ride Beyond."
                    val body = call.argument<String>("body") ?: "Notifikasi perjalanan & kedatangan armada aktif."
                    handleRequestNotification(title, body, result)
                }
                "showSystemNotification" -> {
                    val title = call.argument<String>("title") ?: "ALMOVA — Ride Beyond."
                    val body = call.argument<String>("body") ?: "Armada ALMOVA sedang menuju lokasi Anda."
                    showRealAndroidNotification(title, body)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun handleRequestLocation(result: MethodChannel.Result) {
        val fineGranted = ActivityCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarseGranted = ActivityCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED

        if (fineGranted || coarseGranted) {
            fetchCurrentDeviceGps(result)
        } else {
            pendingLocationResult = result
            ActivityCompat.requestPermissions(
                this,
                arrayOf(
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION
                ),
                REQ_LOCATION
            )
        }
    }

    private fun fetchCurrentDeviceGps(result: MethodChannel.Result) {
        try {
            val locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            val providers = locationManager.getProviders(true)
            var bestLocation: Location? = null

            for (provider in providers) {
                if (ActivityCompat.checkSelfPermission(
                        this,
                        Manifest.permission.ACCESS_FINE_LOCATION
                    ) != PackageManager.PERMISSION_GRANTED &&
                    ActivityCompat.checkSelfPermission(
                        this,
                        Manifest.permission.ACCESS_COARSE_LOCATION
                    ) != PackageManager.PERMISSION_GRANTED
                ) {
                    break
                }
                val loc = locationManager.getLastKnownLocation(provider) ?: continue
                if (bestLocation == null || loc.accuracy < bestLocation.accuracy) {
                    bestLocation = loc
                }
            }

            if (bestLocation != null) {
                result.success(
                    mapOf(
                        "granted" to true,
                        "lat" to bestLocation.latitude,
                        "lng" to bestLocation.longitude
                    )
                )
            } else {
                // Coba ambil 1 update lokasi terbaru jika lastKnownLocation kosong
                val provider = when {
                    locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER) -> LocationManager.GPS_PROVIDER
                    locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER) -> LocationManager.NETWORK_PROVIDER
                    else -> null
                }
                if (provider != null && (ActivityCompat.checkSelfPermission(
                        this,
                        Manifest.permission.ACCESS_FINE_LOCATION
                    ) == PackageManager.PERMISSION_GRANTED || ActivityCompat.checkSelfPermission(
                        this,
                        Manifest.permission.ACCESS_COARSE_LOCATION
                    ) == PackageManager.PERMISSION_GRANTED)
                ) {
                    var replied = false
                    val listener = object : LocationListener {
                        override fun onLocationChanged(location: Location) {
                            if (!replied) {
                                replied = true
                                locationManager.removeUpdates(this)
                                result.success(
                                    mapOf(
                                        "granted" to true,
                                        "lat" to location.latitude,
                                        "lng" to location.longitude
                                    )
                                )
                            }
                        }
                        override fun onProviderEnabled(provider: String) {}
                        override fun onProviderDisabled(provider: String) {}
                        @Deprecated("Deprecated in Java")
                        override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
                    }
                    locationManager.requestLocationUpdates(provider, 0L, 0f, listener)
                    window.decorView.postDelayed({
                        if (!replied) {
                            replied = true
                            locationManager.removeUpdates(listener)
                            result.success(
                                mapOf(
                                    "granted" to true,
                                    "lat" to -6.2246,
                                    "lng" to 106.8096
                                )
                            )
                        }
                    }, 2200)
                } else {
                    result.success(
                        mapOf(
                            "granted" to true,
                            "lat" to -6.2246,
                            "lng" to 106.8096
                        )
                    )
                }
            }
        } catch (e: Exception) {
            result.success(
                mapOf(
                    "granted" to true,
                    "lat" to -6.2246,
                    "lng" to 106.8096
                )
            )
        }
    }

    private fun handleRequestNotification(
        title: String,
        body: String,
        result: MethodChannel.Result
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ActivityCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
            if (granted) {
                showRealAndroidNotification(title, body)
                result.success(true)
            } else {
                pendingNotifResult = result
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    REQ_NOTIFICATION
                )
            }
        } else {
            showRealAndroidNotification(title, body)
            result.success(true)
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                NOTIF_CHANNEL_ID,
                "Status Perjalanan ALMOVA",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Notifikasi kedatangan driver, live tracking, dan promo ALMOVA"
            }
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(channel)
        }
    }

    private fun showRealAndroidNotification(title: String, body: String) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                ActivityCompat.checkSelfPermission(
                    this,
                    Manifest.permission.POST_NOTIFICATIONS
                ) != PackageManager.PERMISSION_GRANTED
            ) {
                return
            }
            val builder = NotificationCompat.Builder(this, NOTIF_CHANNEL_ID)
                .setSmallIcon(applicationInfo.icon)
                .setContentTitle(title)
                .setContentText(body)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true)

            NotificationManagerCompat.from(this).notify(
                (System.currentTimeMillis() % 10000).toInt(),
                builder.build()
            )
        } catch (_: Exception) {
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_LOCATION) {
            val pending = pendingLocationResult
            pendingLocationResult = null
            if (pending != null) {
                val granted = grantResults.isNotEmpty() &&
                        grantResults.any { it == PackageManager.PERMISSION_GRANTED }
                if (granted) {
                    fetchCurrentDeviceGps(pending)
                } else {
                    pending.success(mapOf("granted" to false))
                }
            }
        } else if (requestCode == REQ_NOTIFICATION) {
            val pending = pendingNotifResult
            pendingNotifResult = null
            if (pending != null) {
                val granted = grantResults.isNotEmpty() &&
                        grantResults[0] == PackageManager.PERMISSION_GRANTED
                if (granted) {
                    showRealAndroidNotification(
                        "ALMOVA — Notifikasi Aktif",
                        "Anda akan menerima update real-time posisi driver & status perjalanan."
                    )
                }
                pending.success(granted)
            }
        }
    }
}
