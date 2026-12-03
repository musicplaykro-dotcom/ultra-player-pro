cat << 'EOF' > app/src/main/java/com/myapps/ultraplayer/AlbumArtLoader.kt
package com.myapps.ultraplayer

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.LruCache
import android.util.Size
import android.widget.ImageView
import java.util.concurrent.Executors

object AlbumArtLoader {
    private val cache = object : LruCache<String, Bitmap>(24 * 1024 * 1024) {
        override fun sizeOf(key: String, value: Bitmap): Int = value.byteCount
    }
    private val executor = Executors.newFixedThreadPool(3)
    private val mainHandler = Handler(Looper.getMainLooper())

    fun load(context: Context, uri: Uri?, imageView: ImageView, sizePx: Int = 256, fallbackPaddingDp: Int = 10) {
        if (uri == null) {
            setFallback(context, imageView, fallbackPaddingDp)
            return
        }
        val key = "${uri}_$sizePx"
        imageView.tag = key
        val cached = cache.get(key)
        if (cached != null) {
            applyBitmap(imageView, cached)
            return
        }

        setFallback(context, imageView, fallbackPaddingDp)
        val appCtx = context.applicationContext

        executor.execute {
            val bmp = decodeArt(appCtx, uri, sizePx)
            if (bmp != null) {
                cache.put(key, bmp)
                mainHandler.post {
                    if (imageView.tag == key) {
                        applyBitmap(imageView, bmp)
                    }
                }
            }
        }
    }

    private fun decodeArt(context: Context, uri: Uri, sizePx: Int): Bitmap? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            try {
                val thumb = context.contentResolver.loadThumbnail(uri, Size(sizePx, sizePx), null)
                if (thumb != null) return thumb
            } catch (_: Exception) {}
        }

        val retriever = MediaMetadataRetriever()
        return try {
            retriever.setDataSource(context, uri)
            val pic = retriever.embeddedPicture
            if (pic != null && pic.isNotEmpty()) {
                val opts = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                BitmapFactory.decodeByteArray(pic, 0, pic.size, opts)
                var sample = 1
                while (opts.outWidth / sample > sizePx * 2 || opts.outHeight / sample > sizePx * 2) {
                    sample *= 2
                }
                BitmapFactory.decodeByteArray(pic, 0, pic.size, BitmapFactory.Options().apply { inSampleSize = sample })
            } else {
                retriever.getFrameAtTime(1_000_000L, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
            }
        } catch (_: Exception) {
            null
        } finally {
            try { retriever.release() } catch (_: Exception) {}
        }
    }

    private fun applyBitmap(iv: ImageView, bmp: Bitmap) {
        iv.setPadding(0, 0, 0, 0)
        iv.scaleType = ImageView.ScaleType.CENTER_CROP
        iv.setImageBitmap(bmp)
    }

    private fun setFallback(context: Context, iv: ImageView, padDp: Int) {
        val pad = (padDp * context.resources.displayMetrics.density).toInt()
        iv.setPadding(pad, pad, pad, pad)
        iv.scaleType = ImageView.ScaleType.CENTER_INSIDE
        iv.setImageResource(R.drawable.ic_music_note_art)
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/myapps/ultraplayer/StudioAudioEngine.kt
package com.myapps.ultraplayer

import android.app.AlertDialog
import android.content.Context
import android.graphics.Color
import android.media.audiofx.BassBoost
import android.media.audiofx.DynamicsProcessing
import android.media.audiofx.Equalizer
import android.media.audiofx.LoudnessEnhancer
import android.media.audiofx.PresetReverb
import android.media.audiofx.Virtualizer
import android.os.Build
import android.view.View
import android.widget.AdapterView
import android.widget.ArrayAdapter
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.SeekBar
import android.widget.Spinner
import android.widget.TextView
import android.widget.Toast
import com.google.android.material.switchmaterial.SwitchMaterial

object StudioAudioEngine {

    enum class SoundMode(val label: String) {
        STUDIO_REF("Studio Hi-Res"),
        CINEMA_3D("Cinema 3D"),
        NIGHT_THEATER("Night Theater"),
        DEEP_BASS("Club / Deep Bass"),
        VOCAL_DOC("Vocal / Podcast"),
        CUSTOM("Custom 10-Band")
    }

    private var currentSessionId = 0
    private var dynamicsProcessing: DynamicsProcessing? = null
    private var legacyEq: Equalizer? = null
    private var bassBoost: BassBoost? = null
    private var virtualizer: Virtualizer? = null
    private var reverb: PresetReverb? = null
    private var loudnessEnhancer: LoudnessEnhancer? = null

    var isEnabled: Boolean = true
    var currentMode: SoundMode = SoundMode.STUDIO_REF
    var surroundPercent: Int = 0
    var bassPercent: Int = 0
    var volumeBoostDb: Int = 0
    var limiterEnabled: Boolean = true
    var cinemaHallReverb: Boolean = false

    private val bandFreqs = floatArrayOf(31f, 62f, 125f, 250f, 500f, 1000f, 2000f, 4000f, 8000f, 16000f)
    private val bandNames = arrayOf("31Hz", "62Hz", "125Hz", "250Hz", "500Hz", "1kHz", "2kHz", "4kHz", "8kHz", "16kHz")
    val bandGainsDb = FloatArray(10) { 0f }

    fun selectMode(mode: SoundMode) {
        currentMode = mode
        if (mode != SoundMode.CUSTOM) loadPresetValues(mode)
        applyAll()
    }

    private fun loadPresetValues(mode: SoundMode) {
        val curve = when (mode) {
            SoundMode.STUDIO_REF -> floatArrayOf(0f, 0f, 0f, 0f, 0f, 0f, 0f, 0f, 0f, 0f)
            SoundMode.CINEMA_3D -> floatArrayOf(4.0f, 3.2f, 1.8f, 0.5f, 0.0f, 1.0f, 2.2f, 2.8f, 2.0f, 1.5f)
            SoundMode.NIGHT_THEATER -> floatArrayOf(-1.5f, -0.5f, 0.0f, 1.0f, 2.5f, 3.5f, 4.0f, 2.5f, 1.0f, 0.0f)
            SoundMode.DEEP_BASS -> floatArrayOf(7.0f, 6.0f, 3.5f, 1.0f, -0.5f, 0.0f, 1.0f, 2.0f, 3.0f, 3.0f)
            SoundMode.VOCAL_DOC -> floatArrayOf(-3.5f, -2.5f, -1.0f, 0.5f, 2.0f, 3.5f, 4.0f, 2.5f, 1.0f, 0.0f)
            SoundMode.CUSTOM -> bandGainsDb
        }
        for (i in 0 until 10) bandGainsDb[i] = curve[i]

        when (mode) {
            SoundMode.STUDIO_REF -> { surroundPercent = 0; bassPercent = 0; volumeBoostDb = 0; cinemaHallReverb = false }
            SoundMode.CINEMA_3D -> { surroundPercent = 55; bassPercent = 35; cinemaHallReverb = false }
            SoundMode.NIGHT_THEATER -> { surroundPercent = 20; bassPercent = 10; cinemaHallReverb = false }
            SoundMode.DEEP_BASS -> { surroundPercent = 35; bassPercent = 70; cinemaHallReverb = false }
            SoundMode.VOCAL_DOC -> { surroundPercent = 0; bassPercent = 0; cinemaHallReverb = false }
            SoundMode.CUSTOM -> Unit
        }
    }

    fun attachToSession(audioSessionId: Int) {
        if (audioSessionId <= 0 || audioSessionId == currentSessionId) return
        release()
        currentSessionId = audioSessionId

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                // Safe 10-Band EQ + Soft Limiter (MBC disabled to prevent MIUI/device mute bugs)
                val cfg = DynamicsProcessing.Config.Builder(
                    DynamicsProcessing.VARIANT_FAVOR_FREQUENCY_RESOLUTION,
                    2, true, 10, false, 0, false, 0, true
                ).build()
                dynamicsProcessing = DynamicsProcessing(0, audioSessionId, cfg)
            } catch (_: Exception) { dynamicsProcessing = null }
        }

        if (dynamicsProcessing == null) {
            try { legacyEq = Equalizer(0, audioSessionId) } catch (_: Exception) {}
            try { loudnessEnhancer = LoudnessEnhancer(audioSessionId) } catch (_: Exception) {}
        }

        try { bassBoost = BassBoost(0, audioSessionId) } catch (_: Exception) {}
        try { virtualizer = Virtualizer(0, audioSessionId) } catch (_: Exception) {}
        try { reverb = PresetReverb(0, audioSessionId) } catch (_: Exception) {}

        applyAll()
    }

    fun applyAll() {
        val active = isEnabled && currentMode != SoundMode.STUDIO_REF

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && dynamicsProcessing != null) {
            try {
                val dp = dynamicsProcessing!!
                val needDp = active || (isEnabled && volumeBoostDb > 0)
                dp.enabled = needDp
                if (needDp) {
                    dp.setInputGainAllChannelsTo(volumeBoostDb.toFloat())
                    val eq = DynamicsProcessing.Eq(true, active, 10)
                    for (i in 0 until 10) {
                        val gain = if (active) bandGainsDb[i].coerceIn(-12f, 12f) else 0f
                        eq.setBand(i, DynamicsProcessing.EqBand(true, bandFreqs[i], gain))
                    }
                    dp.setPreEqAllChannelsTo(eq)
                    val limiter = DynamicsProcessing.Limiter(true, limiterEnabled, 0, 1.0f, 60.0f, 10.0f, -0.5f, 0.0f)
                    dp.setLimiterAllChannelsTo(limiter)
                }
            } catch (_: Exception) {}
        } else {
            try {
                legacyEq?.let { eq ->
                    eq.enabled = active
                    val count = eq.numberOfBands.toInt()
                    val range = eq.bandLevelRange
                    for (i in 0 until count) {
                        val mapped = (i * 9) / (count - 1).coerceAtLeast(1)
                        val mB = (bandGainsDb[mapped] * 100f).toInt().coerceIn(range[0].toInt(), range[1].toInt())
                        eq.setBandLevel(i.toShort(), mB.toShort())
                    }
                }
            } catch (_: Exception) {}
            try {
                loudnessEnhancer?.let { le ->
                    le.enabled = isEnabled && volumeBoostDb > 0
                    le.setTargetGain(volumeBoostDb * 100)
                }
            } catch (_: Exception) {}
        }

        try { bassBoost?.let { bb -> bb.enabled = active && bassPercent > 0; if (bb.strengthSupported) bb.setStrength((bassPercent.coerceIn(0, 100) * 10).toShort()) } } catch (_: Exception) {}
        try { virtualizer?.let { vz -> vz.enabled = active && surroundPercent > 0; if (vz.strengthSupported) vz.setStrength((surroundPercent.coerceIn(0, 100) * 10).toShort()) } } catch (_: Exception) {}
        try { reverb?.let { rv -> rv.enabled = active && cinemaHallReverb; if (active && cinemaHallReverb) rv.preset = PresetReverb.PRESET_MEDIUMHALL } } catch (_: Exception) {}
    }

    fun release() {
        try { dynamicsProcessing?.release() } catch (_: Exception) {}
        try { legacyEq?.release() } catch (_: Exception) {}
        try { bassBoost?.release() } catch (_: Exception) {}
        try { virtualizer?.release() } catch (_: Exception) {}
        try { reverb?.release() } catch (_: Exception) {}
        try { loudnessEnhancer?.release() } catch (_: Exception) {}
        dynamicsProcessing = null; legacyEq = null; bassBoost = null; virtualizer = null; reverb = null; loudnessEnhancer = null
        currentSessionId = 0
    }

    fun showMasteringConsole(context: Context, onModeChanged: (() -> Unit)? = null) {
        val root = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(42, 30, 42, 24)
            setBackgroundColor(Color.parseColor("#0B0E24"))
        }

        val masterSwitch = SwitchMaterial(context).apply {
            text = "Master DSP Engine Active"
            setTextColor(Color.WHITE)
            isChecked = isEnabled
            setOnCheckedChangeListener { _, checked -> isEnabled = checked; applyAll(); onModeChanged?.invoke() }
        }
        root.addView(masterSwitch)

        val modeTitle = TextView(context).apply { text = "Sound Profile"; setTextColor(Color.parseColor("#E72C30")); setPadding(0, 16, 0, 6) }
        root.addView(modeTitle)

        val modes = SoundMode.values()
        val modeSpinner = Spinner(context).apply {
            adapter = ArrayAdapter(context, android.R.layout.simple_spinner_dropdown_item, modes.map { it.label })
            setSelection(currentMode.ordinal)
        }
        root.addView(modeSpinner)

        val surroundLabel = TextView(context).apply { text = "3D Theater Surround: $surroundPercent%"; setTextColor(Color.parseColor("#38BDF8")); setPadding(0, 20, 0, 4) }
        val surroundBar = SeekBar(context).apply {
            max = 100; progress = surroundPercent
            setOnSeekBarChangeListener(simpleSeekListener { p, u -> surroundPercent = p; surroundLabel.text = "3D Theater Surround: $p%"; if (u) { currentMode = SoundMode.CUSTOM; applyAll(); onModeChanged?.invoke() } })
        }
        root.addView(surroundLabel); root.addView(surroundBar)

        val bassLabel = TextView(context).apply { text = "Sub-Bass Punch: $bassPercent%"; setTextColor(Color.parseColor("#EC4899")); setPadding(0, 16, 0, 4) }
        val bassBar = SeekBar(context).apply {
            max = 100; progress = bassPercent
            setOnSeekBarChangeListener(simpleSeekListener { p, u -> bassPercent = p; bassLabel.text = "Sub-Bass Punch: $p%"; if (u) { currentMode = SoundMode.CUSTOM; applyAll(); onModeChanged?.invoke() } })
        }
        root.addView(bassLabel); root.addView(bassBar)

        val boostLabel = TextView(context).apply { text = "Clean Volume Boost: +${volumeBoostDb} dB"; setTextColor(Color.parseColor("#34D399")); setPadding(0, 16, 0, 4) }
        val boostBar = SeekBar(context).apply {
            max = 12; progress = volumeBoostDb
            setOnSeekBarChangeListener(simpleSeekListener { p, u -> volumeBoostDb = p; boostLabel.text = "Clean Volume Boost: +$p dB"; if (u) applyAll() })
        }
        root.addView(boostLabel); root.addView(boostBar)

        val eqHeader = TextView(context).apply { text = "10-Band Studio EQ (-12dB to +12dB)"; setTextColor(Color.parseColor("#38BDF8")); setPadding(0, 22, 0, 8) }
        root.addView(eqHeader)

        val bandBars = mutableListOf<SeekBar>()
        val bandLabels = mutableListOf<TextView>()
        for (i in 0 until 10) {
            val lbl = TextView(context).apply { text = "${bandNames[i]}: ${formatDb(bandGainsDb[i])}"; setTextColor(Color.parseColor("#CBD5E1")); textSize = 12f; setPadding(0, 10, 0, 2) }
            val bar = SeekBar(context).apply {
                max = 24; progress = (bandGainsDb[i] + 12f).toInt().coerceIn(0, 24)
                setOnSeekBarChangeListener(simpleSeekListener { p, u ->
                    val db = (p - 12).toFloat(); bandGainsDb[i] = db; lbl.text = "${bandNames[i]}: ${formatDb(db)}"
                    if (u) { currentMode = SoundMode.CUSTOM; applyAll(); onModeChanged?.invoke() }
                })
            }
            bandLabels.add(lbl); bandBars.add(bar); root.addView(lbl); root.addView(bar)
        }

        modeSpinner.onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
            override fun onItemSelected(parent: AdapterView<*>?, view: View?, pos: Int, id: Long) {
                val chosen = modes[pos]
                if (chosen != currentMode) {
                    selectMode(chosen)
                    surroundBar.progress = surroundPercent; bassBar.progress = bassPercent; boostBar.progress = volumeBoostDb
                    for (i in 0 until 10) { bandBars[i].progress = (bandGainsDb[i] + 12f).toInt().coerceIn(0, 24); bandLabels[i].text = "${bandNames[i]}: ${formatDb(bandGainsDb[i])}" }
                    onModeChanged?.invoke()
                }
            }
            override fun onNothingSelected(parent: AdapterView<*>?) {}
        }

        AlertDialog.Builder(context)
            .setTitle("Studio & Theater Audio")
            .setView(ScrollView(context).apply { addView(root) })
            .setPositiveButton("Done", null)
            .setNeutralButton("Pure Flat") { _, _ -> selectMode(SoundMode.STUDIO_REF); onModeChanged?.invoke() }
            .show()
    }

    private fun formatDb(v: Float): String = if (v >= 0f) String.format("+%.1f dB", v) else String.format("%.1f dB", v)

    private fun simpleSeekListener(onChange: (Int, Boolean) -> Unit): SeekBar.OnSeekBarChangeListener {
        return object : SeekBar.OnSeekBarChangeListener {
            override fun onProgressChanged(sb: SeekBar?, progress: Int, fromUser: Boolean) { onChange(progress, fromUser) }
            override fun onStartTrackingTouch(sb: SeekBar?) {}
            override fun onStopTrackingTouch(sb: SeekBar?) {}
        }
    }
}
EOF

python3 - << 'PYEOF'
# 1. Patch activity_main.xml to give miniPlayerArt an ID
xml_path = "app/src/main/res/layout/activity_main.xml"
xml = open(xml_path).read()
if "miniPlayerArt" not in xml:
    xml = xml.replace(
        '<ImageView\n                android:layout_width="match_parent"',
        '<ImageView\n                android:id="@+id/miniPlayerArt"\n                android:layout_width="match_parent"',
        1
    )
    open(xml_path, "w").write(xml)

# 2. Patch MainActivity.kt to render real Song/Video Album Art in Grid, List & Mini-Player
kt_path = "app/src/main/java/com/myapps/ultraplayer/MainActivity.kt"
kt = open(kt_path).read()
if "import android.widget.ImageView" not in kt:
    kt = kt.replace("import android.widget.ImageButton", "import android.widget.ImageButton\nimport android.widget.ImageView", 1)
if "private lateinit var miniPlayerArt: ImageView" not in kt:
    kt = kt.replace("private lateinit var miniPlayerTitle: TextView", "private lateinit var miniPlayerArt: ImageView\n    private lateinit var miniPlayerTitle: TextView", 1)
    kt = kt.replace("miniPlayerTitle = findViewById(R.id.miniPlayerTitle)", "miniPlayerArt = findViewById(R.id.miniPlayerArt)\n        miniPlayerTitle = findViewById(R.id.miniPlayerTitle)", 1)

# Load real art in Mini-Player
kt = kt.replace(
    'val liked = LikedStore.isLiked(this, ctrl.currentMediaItem?.localConfiguration?.uri?.toString())',
    'val curUri = ctrl.currentMediaItem?.localConfiguration?.uri\n            AlbumArtLoader.load(this, curUri, miniPlayerArt, 160, 8)\n            val liked = LikedStore.isLiked(this, curUri?.toString())',
    1
)

# Replace Quick Grid tile placeholder with real ImageView album art
old_grid_thumb = '''        val thumb = TextView(this).apply {
            text = if (entry.isAudio) "♪" else "▶"
            gravity = Gravity.CENTER
            textSize = 18f
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.parseColor(if (entry.isAudio) "#6A1051" else "#1D4ED8"))
            layoutParams = LinearLayout.LayoutParams((52 * resources.displayMetrics.density).toInt(), LinearLayout.LayoutParams.MATCH_PARENT)
        }'''
new_grid_thumb = '''        val thumb = ImageView(this).apply {
            setBackgroundColor(Color.parseColor("#261324"))
            layoutParams = LinearLayout.LayoutParams((54 * resources.displayMetrics.density).toInt(), LinearLayout.LayoutParams.MATCH_PARENT)
        }
        AlbumArtLoader.load(this, entry.uri, thumb, 180, 12)'''
kt = kt.replace(old_grid_thumb, new_grid_thumb, 1)

# Replace Media Row iconBox with real rounded Card + ImageView album art
old_row_icon = '''        val iconBox = TextView(this).apply {
            text = if (entry.isAudio) "♪" else "▶"
            textSize = 17f; gravity = Gravity.CENTER; setTextColor(Color.WHITE)
            background = GradientDrawable().apply {
                setColor(Color.parseColor(if (entry.isAudio) "#1E1B3A" else "#162447"))
                cornerRadius = 20f
            }
            val sz = (46 * resources.displayMetrics.density).toInt()
            layoutParams = LinearLayout.LayoutParams(sz, sz)
        }'''
new_row_icon = '''        val sz = (48 * resources.displayMetrics.density).toInt()
        val artIv = ImageView(this).apply {
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.MATCH_PARENT)
        }
        AlbumArtLoader.load(this, entry.uri, artIv, 180, 10)
        val iconBox = MaterialCardView(this).apply {
            setCardBackgroundColor(Color.parseColor("#1E1B3A"))
            radius = 20f
            cardElevation = 0f
            layoutParams = LinearLayout.LayoutParams(sz, sz)
            addView(artIv)
        }'''
kt = kt.replace(old_row_icon, new_row_icon, 1)
open(kt_path, "w").write(kt)

# 3. Patch PlayerActivity.kt to use high-res AlbumArtLoader for Now Playing screen
p_path = "app/src/main/java/com/myapps/ultraplayer/PlayerActivity.kt"
p = open(p_path).read()
p = p.replace(
    'resetPlaceholderArt()\n        if (uri == null) return',
    'AlbumArtLoader.load(this, uri, albumArtImage, 640, 76)\n        if (uri == null) return',
    1
)
p = p.replace(
    'if (bmp != null) {\n                    albumArtImage.setPadding(0, 0, 0, 0)\n                    albumArtImage.scaleType = ImageView.ScaleType.CENTER_CROP\n                    albumArtImage.setImageBitmap(bmp)\n                } else {\n                    resetPlaceholderArt()\n                }',
    'if (bmp != null) {\n                    albumArtImage.setPadding(0, 0, 0, 0)\n                    albumArtImage.scaleType = ImageView.ScaleType.CENTER_CROP\n                    albumArtImage.setImageBitmap(bmp)\n                }',
    1
)
open(p_path, "w").write(p)
PYEOF
