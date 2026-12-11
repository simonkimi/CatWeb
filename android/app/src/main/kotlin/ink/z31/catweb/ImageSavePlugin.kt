package ink.z31.catweb

import android.Manifest
import android.app.Activity
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.system.ErrnoException
import android.system.OsConstants
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.util.concurrent.Executors

/** No save or check call can present a picker or a permission dialog. */
class ImageSavePlugin : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener, PluginRegistry.RequestPermissionsResultListener {
    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private var binding: ActivityPluginBinding? = null
    private var pending: MethodChannel.Result? = null
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val pickerCode = 39201
    private val permissionCode = 39202
    private val rwFlags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "ink.z31.catweb/image_save")
        channel.setMethodCallHandler(this)
    }
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }
    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addActivityResultListener(this)
        binding.addRequestPermissionsResultListener(this)
    }
    private fun detach() {
        binding?.removeActivityResultListener(this)
        binding?.removeRequestPermissionsResultListener(this)
        binding = null
        pending?.error("targetUnavailable", "Activity detached", null)
        pending = null
    }
    override fun onDetachedFromActivity() = detach()
    override fun onDetachedFromActivityForConfigChanges() = detach()
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "selectDirectory" -> interactive(result) { activity ->
                activity.startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                    addFlags(rwFlags or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or Intent.FLAG_GRANT_PREFIX_URI_PERMISSION)
                }, pickerCode)
            }
            "requestAlbumAuthorization" -> {
                if (Build.VERSION.SDK_INT >= 29 || albumReason() == "ready") result.success(null)
                else interactive(result) { activity ->
                    activity.requestPermissions(arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), permissionCode)
                }
            }
            else -> worker.execute {
                try {
                    val mode = call.argument<String>("mode")
                    val credential = call.argument<String>("credential")
                    val answer: Any? = when (call.method) {
                        "check" -> {
                            val reason = if (mode == "album") albumReason() else directoryReason(credential)
                            mapOf("authorized" to (reason == "ready"), "reason" to reason)
                        }
                        "save" -> {
                            val reason = if (mode == "album") albumReason() else directoryReason(credential)
                            if (reason != "ready") throw SaveError(reason, "Destination is not ready")
                            val bytes = call.argument<ByteArray>("bytes") ?: throw SaveError("invalidInput", "Missing bytes")
                            val name = call.argument<String>("fileName") ?: throw SaveError("invalidInput", "Missing filename")
                            val mime = call.argument<String>("mimeType") ?: throw SaveError("invalidInput", "Missing MIME")
                            if (mode == "album") saveAlbum(bytes, name, mime) else saveDirectory(credential!!, bytes, name, mime)
                        }
                        "releaseDirectory" -> {
                            if (credential != null) {
                                val uri = Uri.parse(credential)
                                context.contentResolver.persistedUriPermissions.firstOrNull { it.uri == uri }?.let {
                                    val flags = (if (it.isReadPermission) Intent.FLAG_GRANT_READ_URI_PERMISSION else 0) or
                                        (if (it.isWritePermission) Intent.FLAG_GRANT_WRITE_URI_PERMISSION else 0)
                                    context.contentResolver.releasePersistableUriPermission(uri, flags)
                                }
                            }
                            null
                        }
                        else -> throw SaveError("invalidInput", "Unknown method")
                    }
                    main.post { result.success(answer) }
                } catch (error: Exception) { main.post { result.error(errorCode(error), error.message, error.toString()) } }
            }
        }
    }
    private fun interactive(result: MethodChannel.Result, block: (Activity) -> Unit) {
        val activity = binding?.activity
        if (pending != null) { result.error("io", "Another setup operation is active", null); return }
        if (activity == null) { result.error("targetUnavailable", "No activity", null); return }
        pending = result
        try { block(activity) } catch (error: Exception) {
            pending = null
            result.error(errorCode(error), error.message, null)
        }
    }
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != pickerCode) return false
        val result = pending ?: return true
        pending = null
        if (resultCode != Activity.RESULT_OK) { result.success(null); return true }
        var acquired: Uri? = null
        var alreadyPersisted = false
        try {
            val uri = data?.data ?: throw SaveError("targetUnavailable", "No directory URI")
            alreadyPersisted = context.contentResolver.persistedUriPermissions.any { it.uri == uri }
            val flags = data.flags and rwFlags
            if (flags and rwFlags != rwFlags) throw SaveError("denied", "Read/write access was not granted")
            context.contentResolver.takePersistableUriPermission(uri, flags)
            acquired = uri
            val document = DocumentsContract.buildDocumentUriUsingTree(uri, DocumentsContract.getTreeDocumentId(uri))
            val name = context.contentResolver.query(document,
                arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME), null, null, null)?.use {
                if (it.moveToFirst()) it.getString(0) else null
            } ?: uri.toString()
            result.success(mapOf("credential" to uri.toString(), "displayName" to name))
        } catch (error: Exception) {
            if (!alreadyPersisted) acquired?.let {
                try { context.contentResolver.releasePersistableUriPermission(it, rwFlags) } catch (_: Exception) {}
            }
            result.error(errorCode(error), error.message, null)
        }
        return true
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grants: IntArray): Boolean {
        if (requestCode != permissionCode) return false
        context.getSharedPreferences("image_save", Context.MODE_PRIVATE).edit().putBoolean("requested", true).apply()
        pending?.success(null)
        pending = null
        return true
    }
    private fun albumReason(): String {
        if (Build.VERSION.SDK_INT >= 29 || context.checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) == PackageManager.PERMISSION_GRANTED) return "ready"
        return if (context.getSharedPreferences("image_save", Context.MODE_PRIVATE).getBoolean("requested", false)) "denied" else "notRequested"
    }
    private fun directoryReason(credential: String?): String {
        if (credential == null) return "directoryNotSelected"
        val tree = Uri.parse(credential)
        if (!context.contentResolver.persistedUriPermissions.any { it.uri == tree && it.isReadPermission && it.isWritePermission }) return "authorizationExpired"
        return try {
            val doc = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
            context.contentResolver.query(doc, arrayOf(DocumentsContract.Document.COLUMN_MIME_TYPE, DocumentsContract.Document.COLUMN_FLAGS), null, null, null)?.use {
                if (!it.moveToFirst() || it.getString(0) != DocumentsContract.Document.MIME_TYPE_DIR) "targetUnavailable"
                else if (it.getInt(1) and DocumentsContract.Document.FLAG_DIR_SUPPORTS_CREATE == 0) "denied"
                else "ready"
            } ?: "targetUnavailable"
        } catch (_: SecurityException) { "authorizationExpired" }
    }
    private fun saveDirectory(credential: String, bytes: ByteArray, name: String, mime: String): Map<String, String> {
        val tree = Uri.parse(credential)
        val parent = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
        // SAF creates a new document (the provider chooses a non-colliding name).
        val uri = DocumentsContract.createDocument(context.contentResolver, parent, mime, name)
            ?: throw IOException("Provider did not create a file")
        try {
            val output = context.contentResolver.openOutputStream(uri, "w") ?: throw IOException("Provider did not open the file")
            output.use { it.write(bytes); it.flush() }
            val actualName = context.contentResolver.query(uri, arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME), null, null, null)?.use {
                if (it.moveToFirst()) it.getString(0) else name
            } ?: name
            return mapOf("fileName" to actualName, "identifier" to uri.toString())
        } catch (error: Exception) {
            try { DocumentsContract.deleteDocument(context.contentResolver, uri) } catch (_: Exception) {}
            throw error
        }
    }
    private fun saveAlbum(bytes: ByteArray, name: String, mime: String): Map<String, String> {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
        if (options.outWidth <= 0 || options.outHeight <= 0) throw SaveError("unsupportedFormat", "Unsupported image data")
        if (Build.VERSION.SDK_INT < 29) return saveLegacyAlbum(bytes, name, mime)
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, name)
            put(MediaStore.Images.Media.MIME_TYPE, mime)
            put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES)
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val resolver = context.contentResolver
        val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values) ?: throw IOException("MediaStore insert failed")
        try {
            val output = resolver.openOutputStream(uri) ?: throw IOException("No media output stream")
            output.use { it.write(bytes); it.flush() }
            val updated = resolver.update(uri, ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) }, null, null)
            if (updated != 1) throw IOException("MediaStore publish failed")
            val actual = resolver.query(uri, arrayOf(MediaStore.Images.Media.DISPLAY_NAME), null, null, null)?.use {
                if (it.moveToFirst()) it.getString(0) else name
            } ?: name
            return mapOf("fileName" to actual, "identifier" to uri.toString())
        } catch (error: Exception) {
            try { resolver.delete(uri, null, null) } catch (_: Exception) {}
            throw error
        }
    }
    @Suppress("DEPRECATION")
    private fun saveLegacyAlbum(bytes: ByteArray, name: String, mime: String): Map<String, String> {
        val dir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
        if (!dir.exists() && !dir.mkdirs()) throw IOException("Cannot create Pictures directory")
        val dot = name.lastIndexOf('.').takeIf { it > 0 } ?: name.length
        for (suffix in 0..9999) {
            val candidate = if (suffix == 0) name else name.substring(0, dot) + " ($suffix)" + name.substring(dot)
            val file = File(dir, candidate)
            if (!file.createNewFile()) continue
            try {
                FileOutputStream(file).use { it.write(bytes); it.fd.sync() }
                MediaScannerConnection.scanFile(context, arrayOf(file.path), arrayOf(mime), null)
                return mapOf("fileName" to candidate, "identifier" to Uri.fromFile(file).toString())
            } catch (error: Exception) { file.delete(); throw error }
        }
        throw IOException("Too many filename collisions")
    }
    private class SaveError(val code: String, message: String) : Exception(message)
    private fun errorCode(error: Exception): String {
        if (error is SaveError) return error.code
        if (error is SecurityException) return "denied"
        if (error is java.io.FileNotFoundException) return "targetUnavailable"
        var cause: Throwable? = error
        while (cause != null) {
            if (cause is ErrnoException && cause.errno == OsConstants.ENOSPC) return "noSpace"
            cause = cause.cause
        }
        return "io"
    }
}
