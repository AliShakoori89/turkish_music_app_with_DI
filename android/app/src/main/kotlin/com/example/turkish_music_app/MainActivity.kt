
package com.example.turkish_music_app

import android.Manifest
import android.content.ContentValues
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {

    companion object {
        private const val DOWNLOAD_CHANNEL =
            "com.example.turkish_music_app/download"
    }

    private val downloadExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            DOWNLOAD_CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "getAndroidSdkInt" -> {
                    result.success(Build.VERSION.SDK_INT)
                }

                "saveToMusic" -> {
                    val sourcePath = call.argument<String>("sourcePath")
                    val fileName = call.argument<String>("fileName")

                    if (sourcePath.isNullOrBlank() || fileName.isNullOrBlank()) {
                        result.error(
                            "INVALID_ARGUMENT",
                            "Source path and file name are required.",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    downloadExecutor.execute {
                        try {
                            val sourceFile = File(sourcePath)

                            if (!sourceFile.isFile) {
                                throw IllegalArgumentException(
                                    "Downloaded file does not exist."
                                )
                            }

                            val savedUri = saveToMusic(sourceFile, fileName)

                            mainHandler.post {
                                result.success(savedUri.toString())
                            }
                        } catch (exception: SecurityException) {
                            mainHandler.post {
                                result.error(
                                    "PERMISSION_DENIED",
                                    exception.message,
                                    null
                                )
                            }
                        } catch (exception: Exception) {
                            mainHandler.post {
                                result.error(
                                    "DOWNLOAD_SAVE_FAILED",
                                    exception.message,
                                    null
                                )
                            }
                        }
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun saveToMusic(sourceFile: File, fileName: String): Uri {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            saveWithMediaStore(sourceFile, fileName)
        } else {
            saveWithLegacyStorage(sourceFile, fileName)
        }
    }

    private fun saveWithMediaStore(
        sourceFile: File,
        fileName: String
    ): Uri {
        val resolver = contentResolver

        val values = ContentValues().apply {
            put(MediaStore.Audio.Media.DISPLAY_NAME, fileName)
            put(MediaStore.Audio.Media.MIME_TYPE, "audio/mpeg")
            put(
                MediaStore.Audio.Media.RELATIVE_PATH,
                Environment.DIRECTORY_MUSIC
            )
            put(MediaStore.Audio.Media.IS_PENDING, 1)
        }

        val collection = MediaStore.Audio.Media.getContentUri(
            MediaStore.VOLUME_EXTERNAL_PRIMARY
        )

        val uri = resolver.insert(collection, values)
            ?: throw IllegalStateException("Could not create MediaStore entry.")

        try {
            resolver.openOutputStream(uri)?.use { output ->
                FileInputStream(sourceFile).use { input ->
                    input.copyTo(output)
                }
            } ?: throw IllegalStateException("Could not open output stream.")

            val completedValues = ContentValues().apply {
                put(MediaStore.Audio.Media.IS_PENDING, 0)
            }

            val updatedRows = resolver.update(uri, completedValues, null, null)

            if (updatedRows <= 0) {
                throw IllegalStateException(
                    "Could not complete MediaStore entry."
                )
            }

            return uri
        } catch (exception: Exception) {
            resolver.delete(uri, null, null)
            throw exception
        }
    }

    private fun saveWithLegacyStorage(
        sourceFile: File,
        fileName: String
    ): Uri {
        if (ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.WRITE_EXTERNAL_STORAGE
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            throw SecurityException("Storage permission is required.")
        }

        val musicDirectory = Environment.getExternalStoragePublicDirectory(
            Environment.DIRECTORY_MUSIC
        )

        if (!musicDirectory.exists() && !musicDirectory.mkdirs()) {
            throw IllegalStateException("Could not create Music directory.")
        }

        val destination = File(musicDirectory, fileName)

        try {
            FileInputStream(sourceFile).use { input ->
                FileOutputStream(destination).use { output ->
                    input.copyTo(output)
                }
            }
        } catch (exception: Exception) {
            destination.delete()
            throw exception
        }

        MediaScannerConnection.scanFile(
            this,
            arrayOf(destination.absolutePath),
            arrayOf("audio/mpeg"),
            null
        )

        return Uri.fromFile(destination)
    }

    override fun onDestroy() {
        downloadExecutor.shutdown()
        super.onDestroy()
    }
}
