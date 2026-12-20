package org.gmpc.gmpc_treasurer

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.telephony.SmsManager
import android.telephony.TelephonyManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val channelName = "gmpc/sms"
    private val smsPermissionRequest = 8124
    private var pendingSmsResult: MethodChannel.Result? = null
    private var pendingPhone: String? = null
    private var pendingMessage: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(statusMap())
                    "send" -> handleSend(call, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleSend(call: MethodCall, result: MethodChannel.Result) {
        val phone = call.argument<String>("phone")?.trim().orEmpty()
        val message = call.argument<String>("message")?.trim().orEmpty()
        if (phone.isEmpty() || message.isEmpty()) {
            result.success(mapOf("ok" to false, "reason" to "Missing phone number or message."))
            return
        }
        if (!hasSmsPermission()) {
            pendingSmsResult = result
            pendingPhone = phone
            pendingMessage = message
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.SEND_SMS),
                smsPermissionRequest,
            )
            return
        }
        result.success(sendNow(phone, message))
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != smsPermissionRequest) return
        val result = pendingSmsResult ?: return
        val phone = pendingPhone
        val message = pendingMessage
        pendingSmsResult = null
        pendingPhone = null
        pendingMessage = null

        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        if (!granted) {
            result.success(
                mapOf(
                    "ok" to false,
                    "reason" to "SMS permission was not allowed. Allow SMS permission or use Open SMS app.",
                ),
            )
            return
        }
        if (phone.isNullOrBlank() || message.isNullOrBlank()) {
            result.success(mapOf("ok" to false, "reason" to "Missing phone number or message."))
            return
        }
        result.success(sendNow(phone, message))
    }

    private fun hasSmsPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.SEND_SMS,
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun statusMap(): Map<String, Any?> {
        val telephony = getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
        val simState = telephony?.simState ?: TelephonyManager.SIM_STATE_UNKNOWN
        val hasSim = simState == TelephonyManager.SIM_STATE_READY
        val smsCapable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            telephony?.isSmsCapable ?: packageManager.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)
        } else {
            packageManager.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)
        }
        val permission = hasSmsPermission()
        val reason = when {
            !smsCapable -> "This device cannot send SMS."
            !hasSim -> "No active SIM card detected. Insert a SIM with SMS and try again."
            !permission -> "SMS permission is needed for auto-send."
            else -> null
        }
        return mapOf(
            "ok" to (smsCapable && hasSim),
            "hasSim" to hasSim,
            "smsCapable" to smsCapable,
            "permissionGranted" to permission,
            "reason" to reason,
        )
    }

    private fun sendNow(phone: String, message: String): Map<String, Any?> {
        val status = statusMap()
        val smsCapable = status["smsCapable"] as? Boolean ?: false
        val hasSim = status["hasSim"] as? Boolean ?: false
        if (!smsCapable) {
            return mapOf("ok" to false, "reason" to "This device cannot send SMS.")
        }
        if (!hasSim) {
            return mapOf(
                "ok" to false,
                "reason" to "No active SIM card detected. Insert a SIM with SMS and try again.",
            )
        }
        return try {
            val smsManager = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                getSystemService(SmsManager::class.java)
            } else {
                @Suppress("DEPRECATION")
                SmsManager.getDefault()
            }
            val parts = smsManager.divideMessage(message)
            if (parts.size <= 1) {
                @Suppress("DEPRECATION")
                smsManager.sendTextMessage(phone, null, message, null, null)
            } else {
                @Suppress("DEPRECATION")
                smsManager.sendMultipartTextMessage(phone, null, parts, null, null)
            }
            mapOf("ok" to true, "reason" to null)
        } catch (e: SecurityException) {
            mapOf(
                "ok" to false,
                "reason" to "SMS permission was not allowed. Allow SMS permission or use Open SMS app.",
            )
        } catch (e: Exception) {
            mapOf(
                "ok" to false,
                "reason" to "SMS could not be sent. Check SIM service/SMS balance, then try again.",
            )
        }
    }
}
