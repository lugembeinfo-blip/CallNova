package com.lugembe.callnova

import android.telecom.Call
import android.telecom.CallScreeningService
import android.os.Build
import androidx.annotation.RequiresApi
import android.database.sqlite.SQLiteDatabase
import java.io.File

/**
 * CallNovaScreeningService
 * 
 * Integrated with the local SQLite database shared with the Flutter app.
 */
@RequiresApi(Build.VERSION_CODES.N)
class CallNovaScreeningService : CallScreeningService() {

    override fun onScreenCall(callDetails: Call.Details) {
        val handle = callDetails.handle
        val phoneNumber = handle?.schemeSpecificPart ?: ""

        // Check if the number is in our offline database
        val isSpam = checkDatabase(phoneNumber)

        val response = CallResponse.Builder()
        
        if (isSpam) {
            response.setDisallowCall(true)
            response.setRejectCall(true)
            response.setSkipCallLog(false)
            response.setSkipNotification(true)
        } else {
            response.setDisallowCall(false)
            response.setRejectCall(false)
            response.setSkipCallLog(false)
            response.setSkipNotification(false)
        }

        respondToCall(callDetails, response.build())
    }

    private fun checkDatabase(phoneNumber: String): Boolean {
        return try {
            // The path used by sqflite on Android is usually in the databases folder
            val dbFile = File(applicationContext.getDatabasePath("callnova_offline.db").absolutePath)
            
            if (!dbFile.exists()) return false

            val db = SQLiteDatabase.openDatabase(dbFile.absolutePath, null, SQLiteDatabase.OPEN_READONLY)
            
            // Clean phone number for comparison if needed
            val cursor = db.rawQuery(
                "SELECT 1 FROM blocked_numbers WHERE phoneNumber = ? AND isSpam = 1",
                arrayOf(phoneNumber)
            )
            
            val exists = cursor.count > 0
            cursor.close()
            db.close()
            exists
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }
}
