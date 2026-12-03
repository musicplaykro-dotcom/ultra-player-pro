rm -rf app
mkdir -p app/src/main/java/com/myapps/ultraplayer
mkdir -p app/src/main/res/layout app/src/main/res/drawable app/src/main/res/values app/src/main/res/menu

cat << 'EOF' > settings.gradle.kts
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "UltraPlayerPro"
include(":app")
EOF

cat << 'EOF' > build.gradle.kts
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
EOF

cat << 'EOF' > gradle.properties
org.gradle.jvmargs=-Xmx3072m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF

cat << 'EOF' > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.myapps.ultraplayer"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.myapps.ultraplayer"
        minSdk = 24
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"

        ndk {
            abiFilters += listOf("arm64-v8a", "armeabi-v7a")
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = false
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")

    implementation("androidx.media3:media3-exoplayer:1.4.1")
    implementation("androidx.media3:media3-exoplayer-hls:1.4.1")
    implementation("androidx.media3:media3-exoplayer-dash:1.4.1")
    implementation("androidx.media3:media3-ui:1.4.1")
    implementation("androidx.media3:media3-session:1.4.1")
    implementation("androidx.media3:media3-common:1.4.1")

    implementation("org.jellyfin.media3:media3-ffmpeg-decoder:1.4.1+1")
}
EOF

cat << 'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />
    <uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />
    <uses-permission
        android:name="android.permission.READ_EXTERNAL_STORAGE"
        android:maxSdkVersion="32" />

    <application
        android:allowBackup="true"
        android:icon="@drawable/ic_launcher"
        android:label="UltraPlayer Pro"
        android:theme="@style/Theme.UltraPlayer"
        android:usesCleartextTraffic="true">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <activity
            android:name=".PlayerActivity"
            android:configChanges="screenSize|smallestScreenSize|screenLayout|orientation|keyboardHidden"
            android:exported="true"
            android:launchMode="singleTop"
            android:supportsPictureInPicture="true"
            android:theme="@style/Theme.UltraPlayer">
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="content" />
                <data android:scheme="file" />
                <data android:scheme="http" />
                <data android:scheme="https" />
                <data android:mimeType="video/*" />
                <data android:mimeType="audio/*" />
            </intent-filter>
        </activity>

        <service
            android:name=".PlaybackService"
            android:exported="true"
            android:foregroundServiceType="mediaPlayback">
            <intent-filter>
                <action android:name="androidx.media3.session.MediaSessionService" />
            </intent-filter>
        </service>
    </application>
</manifest>
EOF

cat << 'EOF' > app/src/main/res/values/themes.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.UltraPlayer" parent="Theme.Material3.Dark.NoActionBar">
        <item name="colorPrimary">#38BDF8</item>
        <item name="colorOnPrimary">#05070E</item>
        <item name="colorSecondary">#818CF8</item>
        <item name="android:windowBackground">#05070E</item>
        <item name="android:statusBarColor">#05070E</item>
        <item name="android:navigationBarColor">#0B0F19</item>
    </style>
</resources>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_launcher.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path android:fillColor="#05070E" android:pathData="M0,0h108v108h-108z" />
    <path android:fillColor="#111C33" android:pathData="M54,10 A44,44 0 1,1 53.9,10 Z" />
    <path android:fillColor="#38BDF8" android:pathData="M42,30 L78,54 L42,78 Z" />
    <path android:fillColor="#818CF8" android:pathData="M28,38 H34 V70 H28 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_tab_video.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M18,4l2,4h-3l-2,-4h-2l2,4h-3l-2,-4H8l2,4H7L5,4H4c-1.1,0 -2,0.9 -2,2v12c0,1.1 0.9,2 2,2h16c1.1,0 2,-0.9 2,-2V4h-4z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_tab_audio.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M12,3v10.55c-0.59,-0.34 -1.27,-0.55 -2,-0.55 -2.21,0 -4,1.79 -4,4s1.79,4 4,4 4,-1.79 4,-4V7h4V3h-6z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_tab_dsp.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M10,20h4V4h-4v16zm-6,0h4v-8H4v8zM16,9v11h4V9h-4z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/menu/bottom_nav_menu.xml
<?xml version="1.0" encoding="utf-8"?>
<menu xmlns:android="http://schemas.android.com/apk/res/android">
    <item
        android:id="@+id/nav_videos"
        android:icon="@drawable/ic_tab_video"
        android:title="Videos" />
    <item
        android:id="@+id/nav_audio"
        android:icon="@drawable/ic_tab_audio"
        android:title="Hi-Res Music" />
    <item
        android:id="@+id/nav_dsp"
        android:icon="@drawable/ic_tab_dsp"
        android:title="Studio DSP" />
</menu>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#05070E"
    android:orientation="vertical">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="#0B0F19"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingHorizontal="18dp"
        android:paddingVertical="14dp">

        <LinearLayout
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_weight="1"
            android:orientation="vertical">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="UltraPlayer Pro"
                android:textColor="#F8FAFC"
                android:textSize="20sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/headerSoundMode"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="DSP: Cinema 3D  |  32-bit Hi-Res + EAC3/DTS"
                android:textColor="#38BDF8"
                android:textSize="11sp" />
        </LinearLayout>

        <com.google.android.material.button.MaterialButton
            android:id="@+id/quickPickFileBtn"
            style="@style/Widget.Material3.Button.TonalButton"
            android:layout_width="wrap_content"
            android:layout_height="38dp"
            android:insetTop="0dp"
            android:insetBottom="0dp"
            android:text="+ File"
            android:textColor="#38BDF8"
            android:textSize="12sp"
            app:backgroundTint="#151E31"
            app:cornerRadius="10dp" />
    </LinearLayout>

    <FrameLayout
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1">

        <LinearLayout
            android:id="@+id/tabVideos"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:orientation="vertical"
            android:padding="14dp">

            <EditText
                android:id="@+id/videoSearchInput"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:background="#111827"
                android:hint="Search movies, clips, folders..."
                android:padding="12dp"
                android:singleLine="true"
                android:textColor="#F8FAFC"
                android:textColorHint="#64748B"
                android:textSize="14sp" />

            <HorizontalScrollView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="10dp"
                android:scrollbars="none">

                <LinearLayout
                    android:id="@+id/folderChipsContainer"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:orientation="horizontal" />
            </HorizontalScrollView>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="8dp"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <TextView
                    android:id="@+id/videoCountText"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="Scanning phone videos..."
                    android:textColor="#94A3B8"
                    android:textSize="12sp"
                    android:textStyle="bold" />

                <com.google.android.material.button.MaterialButton
                    android:id="@+id/refreshVideosBtn"
                    style="@style/Widget.Material3.Button.TextButton"
                    android:layout_width="wrap_content"
                    android:layout_height="34dp"
                    android:insetTop="0dp"
                    android:insetBottom="0dp"
                    android:text="Refresh"
                    android:textColor="#38BDF8"
                    android:textSize="12sp" />
            </LinearLayout>

            <TextView
                android:id="@+id/videoEmptyText"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="28dp"
                android:gravity="center"
                android:text="Koi video nahi mili.\nStorage permission allow karein ya upar '+ File' se play karein."
                android:textColor="#64748B"
                android:textSize="14sp"
                android:visibility="gone" />

            <ScrollView
                android:layout_width="match_parent"
                android:layout_height="0dp"
                android:layout_weight="1">

                <LinearLayout
                    android:id="@+id/videoListContainer"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical" />
            </ScrollView>
        </LinearLayout>

        <LinearLayout
            android:id="@+id/tabAudio"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:orientation="vertical"
            android:padding="14dp"
            android:visibility="gone">

            <EditText
                android:id="@+id/audioSearchInput"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:background="#111827"
                android:hint="Search FLAC, WAV, MP3, songs, artists..."
                android:padding="12dp"
                android:singleLine="true"
                android:textColor="#F8FAFC"
                android:textColorHint="#64748B"
                android:textSize="14sp" />

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="10dp"
                android:orientation="horizontal">

                <com.google.android.material.button.MaterialButton
                    android:id="@+id/playAllAudioBtn"
                    android:layout_width="0dp"
                    android:layout_height="42dp"
                    android:layout_marginEnd="6dp"
                    android:layout_weight="1"
                    android:text="Play All Queue"
                    android:textColor="#05070E"
                    android:textSize="13sp"
                    android:textStyle="bold"
                    app:backgroundTint="#38BDF8"
                    app:cornerRadius="12dp" />

                <com.google.android.material.button.MaterialButton
                    android:id="@+id/shuffleAudioBtn"
                    android:layout_width="0dp"
                    android:layout_height="42dp"
                    android:layout_marginStart="6dp"
                    android:layout_weight="1"
                    android:text="Shuffle Hi-Res"
                    android:textColor="#FFFFFF"
                    android:textSize="13sp"
                    app:backgroundTint="#6366F1"
                    app:cornerRadius="12dp" />
            </LinearLayout>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="8dp"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <TextView
                    android:id="@+id/audioCountText"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="Scanning phone audio..."
                    android:textColor="#94A3B8"
                    android:textSize="12sp"
                    android:textStyle="bold" />

                <com.google.android.material.button.MaterialButton
                    android:id="@+id/refreshAudioBtn"
                    style="@style/Widget.Material3.Button.TextButton"
                    android:layout_width="wrap_content"
                    android:layout_height="34dp"
                    android:insetTop="0dp"
                    android:insetBottom="0dp"
                    android:text="Refresh"
                    android:textColor="#38BDF8"
                    android:textSize="12sp" />
            </LinearLayout>

            <TextView
                android:id="@+id/audioEmptyText"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="28dp"
                android:gravity="center"
                android:text="Koi audio file nahi mili.\nFLAC, WAV, ALAC, MP3, M4A, Opus sab supported hain."
                android:textColor="#64748B"
                android:textSize="14sp"
                android:visibility="gone" />

            <ScrollView
                android:layout_width="match_parent"
                android:layout_height="0dp"
                android:layout_weight="1">

                <LinearLayout
                    android:id="@+id/audioListContainer"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical" />
            </ScrollView>
        </LinearLayout>

        <ScrollView
            android:id="@+id/tabDsp"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:padding="14dp"
            android:visibility="gone">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical">

                <com.google.android.material.card.MaterialCardView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    app:cardBackgroundColor="#111827"
                    app:cardCornerRadius="16dp"
                    app:strokeColor="#1E293B"
                    app:strokeWidth="1dp">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="vertical"
                        android:padding="16dp">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="Theater &amp; Studio DSP Engine"
                            android:textColor="#38BDF8"
                            android:textSize="16sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="4dp"
                            android:text="10-Band DynamicsProcessing + 3D Surround + Dialogue Boost + Anti-Clipping Limiter + 32-bit Float Hi-Res"
                            android:textColor="#94A3B8"
                            android:textSize="12sp" />

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="12dp"
                            android:orientation="horizontal">

                            <com.google.android.material.button.MaterialButton
                                android:id="@+id/modeCinemaBtn"
                                style="@style/Widget.Material3.Button.TonalButton"
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_marginEnd="6dp"
                                android:layout_weight="1"
                                android:text="Cinema 3D"
                                app:backgroundTint="#1E293B"
                                app:cornerRadius="10dp" />

                            <com.google.android.material.button.MaterialButton
                                android:id="@+id/modeStudioBtn"
                                style="@style/Widget.Material3.Button.TonalButton"
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_marginStart="6dp"
                                android:layout_weight="1"
                                android:text="Studio Hi-Res"
                                app:backgroundTint="#1E293B"
                                app:cornerRadius="10dp" />
                        </LinearLayout>

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="8dp"
                            android:orientation="horizontal">

                            <com.google.android.material.button.MaterialButton
                                android:id="@+id/modeNightBtn"
                                style="@style/Widget.Material3.Button.TonalButton"
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_marginEnd="6dp"
                                android:layout_weight="1"
                                android:text="Night Theater"
                                app:backgroundTint="#1E293B"
                                app:cornerRadius="10dp" />

                            <com.google.android.material.button.MaterialButton
                                android:id="@+id/modeBassBtn"
                                style="@style/Widget.Material3.Button.TonalButton"
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_marginStart="6dp"
                                android:layout_weight="1"
                                android:text="Deep Bass"
                                app:backgroundTint="#1E293B"
                                app:cornerRadius="10dp" />
                        </LinearLayout>

                        <com.google.android.material.button.MaterialButton
                            android:id="@+id/openFullDspBtn"
                            android:layout_width="match_parent"
                            android:layout_height="48dp"
                            android:layout_marginTop="12dp"
                            android:text="Open 10-Band Mastering Console"
                            android:textColor="#05070E"
                            android:textStyle="bold"
                            app:backgroundTint="#38BDF8"
                            app:cornerRadius="12dp" />
                    </LinearLayout>
                </com.google.android.material.card.MaterialCardView>

                <com.google.android.material.card.MaterialCardView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="12dp"
                    app:cardBackgroundColor="#111827"
                    app:cardCornerRadius="16dp"
                    app:strokeColor="#1E293B"
                    app:strokeWidth="1dp">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="vertical"
                        android:padding="16dp">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="Playback &amp; Stream Tools"
                            android:textColor="#818CF8"
                            android:textSize="15sp"
                            android:textStyle="bold" />

                        <com.google.android.material.switchmaterial.SwitchMaterial
                            android:id="@+id/bgPlaySwitch"
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="8dp"
                            android:checked="true"
                            android:text="Background Play hamesha ON (Video &amp; Audio)"
                            android:textColor="#E2E8F0" />

                        <com.google.android.material.switchmaterial.SwitchMaterial
                            android:id="@+id/skipSilenceSwitch"
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:checked="false"
                            android:text="Skip Silence (Podcasts / Lectures)"
                            android:textColor="#E2E8F0" />

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="10dp"
                            android:orientation="horizontal">

                            <com.google.android.material.button.MaterialButton
                                android:id="@+id/sleepTimerToolsBtn"
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_marginEnd="6dp"
                                android:layout_weight="1"
                                android:text="Sleep Timer"
                                android:textColor="#FFFFFF"
                                app:backgroundTint="#4F46E5"
                                app:cornerRadius="12dp" />

                            <com.google.android.material.button.MaterialButton
                                android:id="@+id/streamUrlToolsBtn"
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_marginStart="6dp"
                                android:layout_weight="1"
                                android:text="Stream URL"
                                android:textColor="#FFFFFF"
                                app:backgroundTint="#1E293B"
                                app:cornerRadius="12dp" />
                        </LinearLayout>

                        <TextView
                            android:id="@+id/sleepStatusToolsText"
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="8dp"
                            android:text="Sleep Timer: OFF"
                            android:textColor="#94A3B8"
                            android:textSize="12sp" />
                    </LinearLayout>
                </com.google.android.material.card.MaterialCardView>

                <com.google.android.material.card.MaterialCardView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="12dp"
                    app:cardBackgroundColor="#111827"
                    app:cardCornerRadius="16dp">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="vertical"
                        android:padding="16dp">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="Curved Screen Invisible Gestures &amp; Codecs"
                            android:textColor="#38BDF8"
                            android:textSize="14sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="6dp"
                            android:text="Left Up/Down = Brightness  |  Right Up/Down = Volume\nSwipe Left/Right = Seek  |  Hold Screen = 2x Speed\nDouble-Tap = -10s / Play / +10s  |  Pinch = Curved Zoom\nCodecs: AC3, EAC3, DTS, TrueHD, FLAC, WAV, ALAC, MKV, HEVC, AV1"
                            android:textColor="#94A3B8"
                            android:textSize="12sp" />
                    </LinearLayout>
                </com.google.android.material.card.MaterialCardView>
            </LinearLayout>
        </ScrollView>
    </FrameLayout>

    <com.google.android.material.card.MaterialCardView
        android:id="@+id/miniPlayerCard"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_marginHorizontal="10dp"
        android:layout_marginBottom="6dp"
        android:visibility="gone"
        app:cardBackgroundColor="#151E31"
        app:cardCornerRadius="14dp"
        app:strokeColor="#38BDF8"
        app:strokeWidth="1dp">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingHorizontal="12dp"
            android:paddingVertical="8dp">

            <TextView
                android:id="@+id/miniPlayerTitle"
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:ellipsize="end"
                android:maxLines="1"
                android:text="Now Playing..."
                android:textColor="#F8FAFC"
                android:textSize="13sp"
                android:textStyle="bold" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/miniNextBtn"
                style="@style/Widget.Material3.Button.TextButton"
                android:layout_width="wrap_content"
                android:layout_height="36dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Next"
                android:textColor="#94A3B8"
                android:textSize="12sp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/miniPlayPauseBtn"
                style="@style/Widget.Material3.Button.TonalButton"
                android:layout_width="wrap_content"
                android:layout_height="36dp"
                android:layout_marginStart="4dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Pause"
                android:textColor="#05070E"
                android:textSize="12sp"
                app:backgroundTint="#38BDF8" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/miniStopBtn"
                style="@style/Widget.Material3.Button.TextButton"
                android:layout_width="wrap_content"
                android:layout_height="36dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="X"
                android:textColor="#F43F5E" />
        </LinearLayout>
    </com.google.android.material.card.MaterialCardView>

    <com.google.android.material.bottomnavigation.BottomNavigationView
        android:id="@+id/bottomNav"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="#0B0F19"
        app:itemIconTint="#38BDF8"
        app:itemTextColor="#E2E8F0"
        app:menu="@menu/bottom_nav_menu" />
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_player.xml
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#000000">

    <androidx.media3.ui.PlayerView
        android:id="@+id/playerView"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        app:show_buffering="when_playing"
        app:show_subtitle_button="true"
        app:use_controller="true" />

    <LinearLayout
        android:id="@+id/audioOverlay"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:background="#05070E"
        android:gravity="center"
        android:orientation="vertical"
        android:padding="28dp"
        android:visibility="gone">

        <TextView
            android:id="@+id/audioModeBadge"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:background="#151E31"
            android:paddingHorizontal="14dp"
            android:paddingVertical="6dp"
            android:text="HI-RES STUDIO AUDIO"
            android:textColor="#38BDF8"
            android:textSize="12sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/audioOverlayTitle"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="16dp"
            android:gravity="center"
            android:textColor="#F8FAFC"
            android:textSize="20sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/audioOverlayMeta"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="10dp"
            android:text="32-bit Float Pipeline  |  Screen Lock Active"
            android:textColor="#94A3B8"
            android:textSize="12sp" />
    </LinearLayout>

    <View
        android:id="@+id/nightDimOverlay"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:background="#00000000"
        android:clickable="false"
        android:focusable="false" />

    <LinearLayout
        android:id="@+id/topBar"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="top"
        android:background="#B305070E"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingHorizontal="12dp"
        android:paddingTop="28dp"
        android:paddingBottom="10dp">

        <com.google.android.material.button.MaterialButton
            android:id="@+id/backBtn"
            style="@style/Widget.Material3.Button.TextButton"
            android:layout_width="wrap_content"
            android:layout_height="38dp"
            android:insetTop="0dp"
            android:insetBottom="0dp"
            android:text="Back"
            android:textColor="#38BDF8" />

        <LinearLayout
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_weight="1"
            android:orientation="vertical">

            <TextView
                android:id="@+id/playerTitle"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:ellipsize="end"
                android:maxLines="1"
                android:text="UltraPlayer Pro"
                android:textColor="#F8FAFC"
                android:textSize="14sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/codecBadge"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="Initializing 32-bit Engine..."
                android:textColor="#38BDF8"
                android:textSize="11sp"
                android:textStyle="bold" />
        </LinearLayout>

        <TextView
            android:id="@+id/sleepBadge"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:background="#312E81"
            android:paddingHorizontal="8dp"
            android:paddingVertical="4dp"
            android:textColor="#C7D2FE"
            android:textSize="11sp"
            android:textStyle="bold"
            android:visibility="gone" />
    </LinearLayout>

    <TextView
        android:id="@+id/gestureHud"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_gravity="center"
        android:background="#CC0B0F19"
        android:paddingHorizontal="22dp"
        android:paddingVertical="12dp"
        android:textColor="#38BDF8"
        android:textSize="17sp"
        android:textStyle="bold"
        android:visibility="gone" />

    <com.google.android.material.button.MaterialButton
        android:id="@+id/unlockScreenBtn"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_gravity="top|end"
        android:layout_marginTop="34dp"
        android:layout_marginEnd="16dp"
        android:text="Unlock"
        android:textColor="#FFFFFF"
        android:visibility="gone"
        app:backgroundTint="#CC1E293B"
        app:cornerRadius="12dp" />

    <HorizontalScrollView
        android:id="@+id/bottomControls"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="bottom"
        android:background="#B305070E"
        android:paddingHorizontal="10dp"
        android:paddingVertical="8dp"
        android:scrollbars="none">

        <LinearLayout
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:orientation="horizontal">

            <com.google.android.material.button.MaterialButton
                android:id="@+id/dspBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Cinema 3D"
                android:textColor="#05070E"
                android:textSize="11sp"
                android:textStyle="bold"
                app:backgroundTint="#38BDF8"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/bgPlayBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="BG: ON"
                android:textColor="#05070E"
                android:textSize="11sp"
                app:backgroundTint="#818CF8"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/tracksBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Sub / Audio"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/nightDimBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Dim: OFF"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/skipSilenceBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Silence: OFF"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/sleepBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Sleep"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/abLoopBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="A-B"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/audioModeBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Audio Only"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/pipBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="PiP"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/speedBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="1.0x"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/loopBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Loop: OFF"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/resizeBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Fit"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/lockScreenBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Lock"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/rotateBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Rotate"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1E293B"
                app:cornerRadius="10dp" />
        </LinearLayout>
    </HorizontalScrollView>
</FrameLayout>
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
        CINEMA_3D("Cinema 3D"),
        STUDIO_REF("Studio Hi-Res"),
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
    var currentMode: SoundMode = SoundMode.CINEMA_3D
    var surroundPercent: Int = 55
    var bassPercent: Int = 35
    var volumeBoostDb: Int = 0
    var limiterEnabled: Boolean = true
    var dialogueBoostEnabled: Boolean = true
    var cinemaHallReverb: Boolean = false

    private val bandFreqs = floatArrayOf(31f, 62f, 125f, 250f, 500f, 1000f, 2000f, 4000f, 8000f, 16000f)
    private val bandNames = arrayOf("31Hz", "62Hz", "125Hz", "250Hz", "500Hz", "1kHz", "2kHz", "4kHz", "8kHz", "16kHz")
    val bandGainsDb = FloatArray(10) { 0f }

    init {
        loadPresetValues(SoundMode.CINEMA_3D)
    }

    fun selectMode(mode: SoundMode) {
        currentMode = mode
        if (mode != SoundMode.CUSTOM) {
            loadPresetValues(mode)
        }
        applyAll()
    }

    private fun loadPresetValues(mode: SoundMode) {
        val curve = when (mode) {
            SoundMode.CINEMA_3D -> floatArrayOf(4.5f, 3.8f, 2.0f, 0.5f, 0.0f, 1.2f, 2.5f, 3.0f, 2.2f, 1.8f)
            SoundMode.STUDIO_REF -> floatArrayOf(0f, 0f, 0f, 0f, 0f, 0f, 0f, 0f, 0f, 0f)
            SoundMode.NIGHT_THEATER -> floatArrayOf(-2.0f, -1.0f, 0.0f, 1.0f, 2.5f, 4.0f, 4.5f, 3.0f, 1.0f, 0.0f)
            SoundMode.DEEP_BASS -> floatArrayOf(7.5f, 6.5f, 4.0f, 1.0f, -0.5f, 0.0f, 1.0f, 2.0f, 3.0f, 3.5f)
            SoundMode.VOCAL_DOC -> floatArrayOf(-4.0f, -3.0f, -1.5f, 0.5f, 2.0f, 4.0f, 4.5f, 3.0f, 1.0f, -0.5f)
            SoundMode.CUSTOM -> bandGainsDb
        }
        for (i in 0 until 10) bandGainsDb[i] = curve[i]

        when (mode) {
            SoundMode.CINEMA_3D -> {
                surroundPercent = 60
                bassPercent = 35
                dialogueBoostEnabled = true
                limiterEnabled = true
                cinemaHallReverb = false
            }
            SoundMode.STUDIO_REF -> {
                surroundPercent = 0
                bassPercent = 0
                volumeBoostDb = 0
                dialogueBoostEnabled = false
                limiterEnabled = true
                cinemaHallReverb = false
            }
            SoundMode.NIGHT_THEATER -> {
                surroundPercent = 25
                bassPercent = 10
                dialogueBoostEnabled = true
                limiterEnabled = true
                cinemaHallReverb = false
            }
            SoundMode.DEEP_BASS -> {
                surroundPercent = 40
                bassPercent = 75
                dialogueBoostEnabled = false
                limiterEnabled = true
                cinemaHallReverb = false
            }
            SoundMode.VOCAL_DOC -> {
                surroundPercent = 0
                bassPercent = 0
                dialogueBoostEnabled = true
                limiterEnabled = true
                cinemaHallReverb = false
            }
            SoundMode.CUSTOM -> Unit
        }
    }

    fun attachToSession(audioSessionId: Int) {
        if (audioSessionId <= 0 || audioSessionId == currentSessionId) return
        release()
        currentSessionId = audioSessionId

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                val cfg = DynamicsProcessing.Config.Builder(
                    DynamicsProcessing.VARIANT_FAVOR_FREQUENCY_RESOLUTION,
                    2,
                    true, 10,
                    true, 3,
                    false, 0,
                    true
                ).build()
                dynamicsProcessing = DynamicsProcessing(0, audioSessionId, cfg)
            } catch (_: Exception) {
                dynamicsProcessing = null
            }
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
                dp.enabled = isEnabled
                dp.setInputGainAllChannelsTo(if (isEnabled) volumeBoostDb.toFloat() else 0f)

                val eq = DynamicsProcessing.Eq(true, active, 10)
                for (i in 0 until 10) {
                    val gain = if (active) bandGainsDb[i].coerceIn(-12f, 12f) else 0f
                    eq.setBand(i, DynamicsProcessing.EqBand(true, bandFreqs[i], gain))
                }
                dp.setPreEqAllChannelsTo(eq)

                val mbcOn = active && (dialogueBoostEnabled || currentMode == SoundMode.NIGHT_THEATER)
                val mbc = DynamicsProcessing.Mbc(true, mbcOn, 3)
                val isNight = currentMode == SoundMode.NIGHT_THEATER
                mbc.setBand(0, DynamicsProcessing.MbcBand(
                    true, 250f, 10f, 120f,
                    if (isNight) 4.0f else 1.8f,
                    if (isNight) -24f else -16f,
                    6f, -90f, 1.0f, 0f, if (isNight) -1.5f else 0.5f
                ))
                mbc.setBand(1, DynamicsProcessing.MbcBand(
                    true, 4000f, 5f, 80f,
                    if (isNight) 3.5f else 2.2f,
                    if (isNight) -26f else -20f,
                    6f, -90f, 1.0f, 0f, if (dialogueBoostEnabled) 2.5f else 0f
                ))
                mbc.setBand(2, DynamicsProcessing.MbcBand(
                    true, 20000f, 5f, 70f,
                    if (isNight) 3.0f else 1.6f,
                    -18f, 6f, -90f, 1.0f, 0f, if (isNight) 0f else 1.0f
                ))
                dp.setMbcAllChannelsTo(mbc)

                val limiter = DynamicsProcessing.Limiter(
                    true,
                    isEnabled && limiterEnabled,
                    0,
                    1.0f,
                    60.0f,
                    10.0f,
                    -0.5f,
                    0.0f
                )
                dp.setLimiterAllChannelsTo(limiter)
            } catch (_: Exception) {
            }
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

        try {
            bassBoost?.let { bb ->
                bb.enabled = active && bassPercent > 0
                if (bb.strengthSupported) {
                    bb.setStrength((bassPercent.coerceIn(0, 100) * 10).toShort())
                }
            }
        } catch (_: Exception) {}

        try {
            virtualizer?.let { vz ->
                vz.enabled = active && surroundPercent > 0
                if (vz.strengthSupported) {
                    vz.setStrength((surroundPercent.coerceIn(0, 100) * 10).toShort())
                }
            }
        } catch (_: Exception) {}

        try {
            reverb?.let { rv ->
                rv.enabled = active && cinemaHallReverb
                if (active && cinemaHallReverb) {
                    rv.preset = PresetReverb.PRESET_MEDIUMHALL
                }
            }
        } catch (_: Exception) {}
    }

    fun release() {
        try { dynamicsProcessing?.release() } catch (_: Exception) {}
        try { legacyEq?.release() } catch (_: Exception) {}
        try { bassBoost?.release() } catch (_: Exception) {}
        try { virtualizer?.release() } catch (_: Exception) {}
        try { reverb?.release() } catch (_: Exception) {}
        try { loudnessEnhancer?.release() } catch (_: Exception) {}
        dynamicsProcessing = null
        legacyEq = null
        bassBoost = null
        virtualizer = null
        reverb = null
        loudnessEnhancer = null
        currentSessionId = 0
    }

    fun showMasteringConsole(context: Context, onModeChanged: (() -> Unit)? = null) {
        if (currentSessionId == 0) {
            Toast.makeText(
                context,
                "Settings save hongi aur koi media play karte hi live apply ho jayengi.",
                Toast.LENGTH_SHORT
            ).show()
        }

        val root = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(42, 30, 42, 24)
            setBackgroundColor(Color.parseColor("#0B0F19"))
        }

        val masterSwitch = SwitchMaterial(context).apply {
            text = "Master DSP Engine Active"
            setTextColor(Color.WHITE)
            isChecked = isEnabled
            setOnCheckedChangeListener { _, checked ->
                isEnabled = checked
                applyAll()
                onModeChanged?.invoke()
            }
        }
        root.addView(masterSwitch)

        val modeTitle = TextView(context).apply {
            text = "Sound Profile"
            setTextColor(Color.parseColor("#38BDF8"))
            setPadding(0, 16, 0, 6)
        }
        root.addView(modeTitle)

        val modes = SoundMode.values()
        val modeSpinner = Spinner(context).apply {
            adapter = ArrayAdapter(
                context,
                android.R.layout.simple_spinner_dropdown_item,
                modes.map { it.label }
            )
            setSelection(currentMode.ordinal)
        }
        root.addView(modeSpinner)

        val surroundLabel = TextView(context).apply {
            text = "3D Theater Surround Width: $surroundPercent%"
            setTextColor(Color.parseColor("#38BDF8"))
            setPadding(0, 20, 0, 4)
        }
        val surroundBar = SeekBar(context).apply {
            max = 100
            progress = surroundPercent
            setOnSeekBarChangeListener(simpleSeekListener { p, fromUser ->
                surroundPercent = p
                surroundLabel.text = "3D Theater Surround Width: $p%"
                if (fromUser) {
                    currentMode = SoundMode.CUSTOM
                    applyAll()
                    onModeChanged?.invoke()
                }
            })
        }
        root.addView(surroundLabel)
        root.addView(surroundBar)

        val bassLabel = TextView(context).apply {
            text = "Sub-Bass Punch: $bassPercent%"
            setTextColor(Color.parseColor("#818CF8"))
            setPadding(0, 16, 0, 4)
        }
        val bassBar = SeekBar(context).apply {
            max = 100
            progress = bassPercent
            setOnSeekBarChangeListener(simpleSeekListener { p, fromUser ->
                bassPercent = p
                bassLabel.text = "Sub-Bass Punch: $p%"
                if (fromUser) {
                    currentMode = SoundMode.CUSTOM
                    applyAll()
                    onModeChanged?.invoke()
                }
            })
        }
        root.addView(bassLabel)
        root.addView(bassBar)

        val boostLabel = TextView(context).apply {
            text = "Clean Volume Boost: +${volumeBoostDb} dB"
            setTextColor(Color.parseColor("#34D399"))
            setPadding(0, 16, 0, 4)
        }
        val boostBar = SeekBar(context).apply {
            max = 12
            progress = volumeBoostDb
            setOnSeekBarChangeListener(simpleSeekListener { p, fromUser ->
                volumeBoostDb = p
                boostLabel.text = "Clean Volume Boost: +$p dB"
                if (fromUser) applyAll()
            })
        }
        root.addView(boostLabel)
        root.addView(boostBar)

        val dialogueSwitch = SwitchMaterial(context).apply {
            text = "Cinema Dialogue Clarity (MBC)"
            setTextColor(Color.parseColor("#E2E8F0"))
            isChecked = dialogueBoostEnabled
            setOnCheckedChangeListener { _, checked ->
                dialogueBoostEnabled = checked
                applyAll()
            }
        }
        root.addView(dialogueSwitch)

        val limiterSwitch = SwitchMaterial(context).apply {
            text = "Anti-Clipping Soft Limiter (No Distortion)"
            setTextColor(Color.parseColor("#E2E8F0"))
            isChecked = limiterEnabled
            setOnCheckedChangeListener { _, checked ->
                limiterEnabled = checked
                applyAll()
            }
        }
        root.addView(limiterSwitch)

        val hallSwitch = SwitchMaterial(context).apply {
            text = "Cinema Hall Depth (Subtle Reverb)"
            setTextColor(Color.parseColor("#E2E8F0"))
            isChecked = cinemaHallReverb
            setOnCheckedChangeListener { _, checked ->
                cinemaHallReverb = checked
                applyAll()
            }
        }
        root.addView(hallSwitch)

        val eqHeader = TextView(context).apply {
            text = "10-Band Studio Equalizer (-12dB to +12dB)"
            setTextColor(Color.parseColor("#38BDF8"))
            setPadding(0, 22, 0, 8)
        }
        root.addView(eqHeader)

        val bandBars = mutableListOf<SeekBar>()
        val bandLabels = mutableListOf<TextView>()

        for (i in 0 until 10) {
            val lbl = TextView(context).apply {
                val g = bandGainsDb[i]
                text = "${bandNames[i]}: ${formatDb(g)}"
                setTextColor(Color.parseColor("#CBD5E1"))
                textSize = 12f
                setPadding(0, 10, 0, 2)
            }
            val bar = SeekBar(context).apply {
                max = 24
                progress = (bandGainsDb[i] + 12f).toInt().coerceIn(0, 24)
                setOnSeekBarChangeListener(simpleSeekListener { p, fromUser ->
                    val db = (p - 12).toFloat()
                    bandGainsDb[i] = db
                    lbl.text = "${bandNames[i]}: ${formatDb(db)}"
                    if (fromUser) {
                        currentMode = SoundMode.CUSTOM
                        applyAll()
                        onModeChanged?.invoke()
                    }
                })
            }
            bandLabels.add(lbl)
            bandBars.add(bar)
            root.addView(lbl)
            root.addView(bar)
        }

        modeSpinner.onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
            override fun onItemSelected(parent: AdapterView<*>?, view: View?, pos: Int, id: Long) {
                val chosen = modes[pos]
                if (chosen != currentMode) {
                    selectMode(chosen)
                    surroundBar.progress = surroundPercent
                    bassBar.progress = bassPercent
                    boostBar.progress = volumeBoostDb
                    dialogueSwitch.isChecked = dialogueBoostEnabled
                    limiterSwitch.isChecked = limiterEnabled
                    hallSwitch.isChecked = cinemaHallReverb
                    for (i in 0 until 10) {
                        bandBars[i].progress = (bandGainsDb[i] + 12f).toInt().coerceIn(0, 24)
                        bandLabels[i].text = "${bandNames[i]}: ${formatDb(bandGainsDb[i])}"
                    }
                    onModeChanged?.invoke()
                }
            }
            override fun onNothingSelected(parent: AdapterView<*>?) {}
        }

        val scroll = ScrollView(context).apply { addView(root) }

        AlertDialog.Builder(context)
            .setTitle("Studio & Theater Audio Console")
            .setView(scroll)
            .setPositiveButton("Done", null)
            .setNeutralButton("Pure Flat") { _, _ ->
                selectMode(SoundMode.STUDIO_REF)
                onModeChanged?.invoke()
            }
            .show()
    }

    private fun formatDb(v: Float): String {
        return if (v >= 0f) String.format("+%.1f dB", v) else String.format("%.1f dB", v)
    }

    private fun simpleSeekListener(onChange: (Int, Boolean) -> Unit): SeekBar.OnSeekBarChangeListener {
        return object : SeekBar.OnSeekBarChangeListener {
            override fun onProgressChanged(sb: SeekBar?, progress: Int, fromUser: Boolean) {
                onChange(progress, fromUser)
            }
            override fun onStartTrackingTouch(sb: SeekBar?) {}
            override fun onStopTrackingTouch(sb: SeekBar?) {}
        }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/myapps/ultraplayer/PlaybackService.kt
package com.myapps.ultraplayer

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import androidx.annotation.OptIn
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.Player
import androidx.media3.common.util.UnstableApi
import androidx.media3.exoplayer.DefaultRenderersFactory
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.audio.AudioSink
import androidx.media3.exoplayer.audio.DefaultAudioSink
import androidx.media3.session.MediaSession
import androidx.media3.session.MediaSessionService

@OptIn(UnstableApi::class)
class PlaybackService : MediaSessionService() {

    private var mediaSession: MediaSession? = null

    companion object {
        private var activePlayer: ExoPlayer? = null
        private val timerHandler = Handler(Looper.getMainLooper())
        private var sleepEndTimeMs: Long = 0L
        var skipSilence: Boolean = false
            private set

        private val sleepRunnable = Runnable {
            activePlayer?.pause()
            sleepEndTimeMs = 0L
        }

        fun setSkipSilenceEnabled(enabled: Boolean) {
            skipSilence = enabled
            activePlayer?.skipSilenceEnabled = enabled
        }

        fun setSleepTimerMinutes(minutes: Int) {
            timerHandler.removeCallbacks(sleepRunnable)
            if (minutes <= 0) {
                sleepEndTimeMs = 0L
                return
            }
            val delayMs = minutes * 60_000L
            sleepEndTimeMs = System.currentTimeMillis() + delayMs
            timerHandler.postDelayed(sleepRunnable, delayMs)
        }

        fun getRemainingSleepMs(): Long {
            val rem = sleepEndTimeMs - System.currentTimeMillis()
            if (rem <= 0L) {
                sleepEndTimeMs = 0L
                return 0L
            }
            return rem
        }
    }

    override fun onCreate() {
        super.onCreate()

        val renderersFactory = object : DefaultRenderersFactory(this) {
            override fun buildAudioSink(
                context: Context,
                enableFloatOutput: Boolean,
                enableAudioTrackPlaybackParams: Boolean
            ): AudioSink {
                return DefaultAudioSink.Builder(context)
                    .setEnableFloatOutput(true)
                    .setEnableAudioTrackPlaybackParams(enableAudioTrackPlaybackParams)
                    .build()
            }
        }.apply {
            setExtensionRendererMode(DefaultRenderersFactory.EXTENSION_RENDERER_MODE_ON)
            setEnableDecoderFallback(true)
        }

        val audioAttributes = AudioAttributes.Builder()
            .setUsage(C.USAGE_MEDIA)
            .setContentType(C.AUDIO_CONTENT_TYPE_MOVIE)
            .build()

        val player = ExoPlayer.Builder(this, renderersFactory)
            .setAudioAttributes(audioAttributes, true)
            .setHandleAudioBecomingNoisy(true)
            .build()

        player.skipSilenceEnabled = skipSilence
        activePlayer = player

        player.addListener(object : Player.Listener {
            override fun onPlaybackStateChanged(playbackState: Int) {
                val sid = player.audioSessionId
                if (sid != C.AUDIO_SESSION_ID_UNSET) {
                    StudioAudioEngine.attachToSession(sid)
                }
            }

            override fun onIsPlayingChanged(isPlaying: Boolean) {
                val sid = player.audioSessionId
                if (isPlaying && sid != C.AUDIO_SESSION_ID_UNSET) {
                    StudioAudioEngine.attachToSession(sid)
                }
            }
        })

        val openPlayerIntent = Intent(this, PlayerActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            openPlayerIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        mediaSession = MediaSession.Builder(this, player)
            .setSessionActivity(pendingIntent)
            .build()
    }

    override fun onGetSession(controllerInfo: MediaSession.ControllerInfo): MediaSession? {
        return mediaSession
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        val player = mediaSession?.player
        if (player == null || !player.playWhenReady || player.mediaItemCount == 0) {
            stopSelf()
        }
    }

    override fun onDestroy() {
        timerHandler.removeCallbacks(sleepRunnable)
        sleepEndTimeMs = 0L
        StudioAudioEngine.release()
        activePlayer = null
        mediaSession?.run {
            player.release()
            release()
            mediaSession = null
        }
        super.onDestroy()
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/myapps/ultraplayer/PlayerActivity.kt
package com.myapps.ultraplayer

import android.app.AlertDialog
import android.app.PictureInPictureParams
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.res.Configuration
import android.graphics.Color
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.GestureDetector
import android.view.MotionEvent
import android.view.ScaleGestureDetector
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.annotation.OptIn
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.MediaMetadata
import androidx.media3.common.MimeTypes
import androidx.media3.common.Player
import androidx.media3.common.TrackSelectionOverride
import androidx.media3.common.Tracks
import androidx.media3.common.util.UnstableApi
import androidx.media3.session.MediaController
import androidx.media3.session.SessionToken
import androidx.media3.ui.AspectRatioFrameLayout
import androidx.media3.ui.CaptionStyleCompat
import androidx.media3.ui.PlayerView
import androidx.media3.ui.SubtitleView
import com.google.android.material.button.MaterialButton
import com.google.common.util.concurrent.ListenableFuture
import kotlin.math.abs

@OptIn(UnstableApi::class)
class PlayerActivity : AppCompatActivity() {

    private lateinit var playerView: PlayerView
    private lateinit var topBar: LinearLayout
    private lateinit var bottomControls: View
    private lateinit var audioOverlay: LinearLayout
    private lateinit var audioOverlayTitle: TextView
    private lateinit var audioOverlayMeta: TextView
    private lateinit var nightDimOverlay: View
    private lateinit var playerTitle: TextView
    private lateinit var codecBadge: TextView
    private lateinit var sleepBadge: TextView
    private lateinit var gestureHud: TextView
    private lateinit var unlockScreenBtn: MaterialButton

    private lateinit var dspBtn: MaterialButton
    private lateinit var bgPlayBtn: MaterialButton
    private lateinit var nightDimBtn: MaterialButton
    private lateinit var skipSilenceBtn: MaterialButton
    private lateinit var audioModeBtn: MaterialButton
    private lateinit var abLoopBtn: MaterialButton
    private lateinit var speedBtn: MaterialButton
    private lateinit var loopBtn: MaterialButton
    private lateinit var resizeBtn: MaterialButton

    private var controllerFuture: ListenableFuture<MediaController>? = null
    private var mediaController: MediaController? = null

    private var queueUris: List<Uri> = emptyList()
    private var queueTitles: List<String> = emptyList()
    private var startIndex: Int = 0
    private var shouldLoadQueue = false

    private var backgroundPlayEnabled = true
    private var audioOnlyMode = false
    private var isScreenLocked = false
    private var nightDimLevel = 0
    private var subScale = 1.0f
    private var subColor = Color.WHITE
    private val speeds = floatArrayOf(0.25f, 0.5f, 0.75f, 1.0f, 1.25f, 1.5f, 2.0f, 3.0f)
    private var speedIndex = 3
    private var resizeIndex = 0
    private var isLooping = false

    private var abPointA: Long = -1L
    private var abPointB: Long = -1L

    private enum class GestureMode { NONE, BRIGHTNESS, VOLUME, SEEK, HOLD_2X }
    private var activeGesture = GestureMode.NONE
    private var startBrightness = 0.5f
    private var startVolumeFloat = 0f
    private var seekStartPosMs = 0L
    private var seekTargetPosMs = 0L
    private var speedBeforeHold = 1.0f
    private var edgeMarginPx = 0f

    private val uiHandler = Handler(Looper.getMainLooper())
    private val hideHudRunnable = Runnable { gestureHud.visibility = View.GONE }

    private val tickerRunnable = object : Runnable {
        override fun run() {
            val remMs = PlaybackService.getRemainingSleepMs()
            if (remMs > 0L) {
                val mins = (remMs / 60_000L).toInt()
                val secs = ((remMs % 60_000L) / 1000L).toInt()
                sleepBadge.text = String.format("Sleep %02d:%02d", mins, secs)
                sleepBadge.visibility = View.VISIBLE
            } else {
                sleepBadge.visibility = View.GONE
            }

            val ctrl = mediaController
            if (ctrl != null && abPointA >= 0L && abPointB > abPointA) {
                if (ctrl.currentPosition >= abPointB) {
                    ctrl.seekTo(abPointA)
                }
            }
            uiHandler.postDelayed(this, 350L)
        }
    }

    private val pickSubtitleLauncher = registerForActivityResult(
        ActivityResultContracts.OpenDocument()
    ) { subUri: Uri? ->
        if (subUri != null) attachExternalSubtitle(subUri)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableCurvedEdgeFullscreen()
        setContentView(R.layout.activity_player)

        edgeMarginPx = 36f * resources.displayMetrics.density

        val prefs = getSharedPreferences("ultraplayer_prefs", Context.MODE_PRIVATE)
        backgroundPlayEnabled = prefs.getBoolean("bg_play_default", true)

        bindViews()
        parseIncomingIntent(intent)
        setupButtons()
        setupInvisibleGestures()
        updateUiStates()
        applySubtitleStyle()
    }

    private fun enableCurvedEdgeFullscreen() {
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        WindowCompat.setDecorFitsSystemWindows(window, false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }
        hideSystemBars()
    }

    private fun hideSystemBars() {
        val controller = WindowInsetsControllerCompat(window, window.decorView)
        controller.systemBarsBehavior =
            WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        controller.hide(WindowInsetsCompat.Type.systemBars())
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) hideSystemBars()
    }

    private fun bindViews() {
        playerView = findViewById(R.id.playerView)
        topBar = findViewById(R.id.topBar)
        bottomControls = findViewById(R.id.bottomControls)
        audioOverlay = findViewById(R.id.audioOverlay)
        audioOverlayTitle = findViewById(R.id.audioOverlayTitle)
        audioOverlayMeta = findViewById(R.id.audioOverlayMeta)
        nightDimOverlay = findViewById(R.id.nightDimOverlay)
        playerTitle = findViewById(R.id.playerTitle)
        codecBadge = findViewById(R.id.codecBadge)
        sleepBadge = findViewById(R.id.sleepBadge)
        gestureHud = findViewById(R.id.gestureHud)
        unlockScreenBtn = findViewById(R.id.unlockScreenBtn)

        dspBtn = findViewById(R.id.dspBtn)
        bgPlayBtn = findViewById(R.id.bgPlayBtn)
        nightDimBtn = findViewById(R.id.nightDimBtn)
        skipSilenceBtn = findViewById(R.id.skipSilenceBtn)
        audioModeBtn = findViewById(R.id.audioModeBtn)
        abLoopBtn = findViewById(R.id.abLoopBtn)
        speedBtn = findViewById(R.id.speedBtn)
        loopBtn = findViewById(R.id.loopBtn)
        resizeBtn = findViewById(R.id.resizeBtn)

        playerView.setControllerVisibilityListener(PlayerView.ControllerVisibilityListener { vis ->
            if (!isScreenLocked) {
                val isInPip = Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && isInPictureInPictureMode
                if (!isInPip) {
                    topBar.visibility = vis
                    bottomControls.visibility = vis
                }
            }
        })
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        parseIncomingIntent(intent)
        if (shouldLoadQueue && mediaController != null) {
            loadQueueIntoController(mediaController!!)
        }
    }

    private fun parseIncomingIntent(intent: Intent?) {
        if (intent == null) return
        val multiUris = intent.getStringArrayListExtra("MEDIA_URIS")
        val multiTitles = intent.getStringArrayListExtra("MEDIA_TITLES")
        if (!multiUris.isNullOrEmpty()) {
            queueUris = multiUris.map { Uri.parse(it) }
            queueTitles = multiTitles ?: multiUris.map { Uri.parse(it).lastPathSegment ?: "Media" }
            startIndex = intent.getIntExtra("START_INDEX", 0).coerceIn(0, queueUris.size - 1)
            shouldLoadQueue = true
            val title = queueTitles.getOrElse(startIndex) { "Media" }
            playerTitle.text = title
            audioOverlayTitle.text = title
            return
        }

        val singleUri = intent.getStringExtra("MEDIA_URI")?.let { Uri.parse(it) }
            ?: if (intent.action == Intent.ACTION_VIEW) intent.data else null

        if (singleUri != null) {
            val title = intent.getStringExtra("MEDIA_TITLE")
                ?: singleUri.lastPathSegment
                ?: "Media Playback"
            queueUris = listOf(singleUri)
            queueTitles = listOf(title)
            startIndex = 0
            shouldLoadQueue = true
            playerTitle.text = title
            audioOverlayTitle.text = title
        }
    }

    private fun setupInvisibleGestures() {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val maxVol = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)

        val scaleDetector = ScaleGestureDetector(this, object : ScaleGestureDetector.SimpleOnScaleGestureListener() {
            override fun onScale(detector: ScaleGestureDetector): Boolean {
                if (isScreenLocked) return true
                if (detector.scaleFactor > 1.07f && resizeIndex != 1) {
                    resizeIndex = 1
                    playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_ZOOM
                    resizeBtn.text = "Zoom"
                    showHud("Curved Full Zoom")
                } else if (detector.scaleFactor < 0.93f && resizeIndex != 0) {
                    resizeIndex = 0
                    playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_FIT
                    resizeBtn.text = "Fit"
                    showHud("Original Fit")
                }
                return true
            }
        })

        val gestureDetector = GestureDetector(this, object : GestureDetector.SimpleOnGestureListener() {
            override fun onDown(e: MotionEvent): Boolean {
                activeGesture = GestureMode.NONE
                val lp = window.attributes
                startBrightness = if (lp.screenBrightness < 0f) 0.5f else lp.screenBrightness
                startVolumeFloat = audioManager.getStreamVolume(AudioManager.STREAM_MUSIC).toFloat()
                seekStartPosMs = mediaController?.currentPosition ?: 0L
                seekTargetPosMs = seekStartPosMs
                return true
            }

            override fun onSingleTapConfirmed(e: MotionEvent): Boolean {
                if (isScreenLocked) {
                    unlockScreenBtn.visibility = View.VISIBLE
                    return true
                }
                if (playerView.isControllerFullyVisible) {
                    playerView.hideController()
                } else {
                    playerView.showController()
                }
                return true
            }

            override fun onLongPress(e: MotionEvent) {
                if (isScreenLocked || activeGesture != GestureMode.NONE) return
                val ctrl = mediaController ?: return
                activeGesture = GestureMode.HOLD_2X
                speedBeforeHold = speeds[speedIndex]
                ctrl.setPlaybackSpeed(2.0f)
                showHudPersistent("2.0x Fast Forward >>")
            }

            override fun onDoubleTap(e: MotionEvent): Boolean {
                if (isScreenLocked) return true
                val ctrl = mediaController ?: return true
                val w = playerView.width.coerceAtLeast(1)
                when {
                    e.x < w * 0.35f -> {
                        ctrl.seekTo((ctrl.currentPosition - 10_000L).coerceAtLeast(0L))
                        showHud("<< -10s")
                    }
                    e.x > w * 0.65f -> {
                        val dur = ctrl.duration
                        val target = if (dur > 0) (ctrl.currentPosition + 10_000L).coerceAtMost(dur) else ctrl.currentPosition + 10_000L
                        ctrl.seekTo(target)
                        showHud("+10s >>")
                    }
                    else -> {
                        if (ctrl.isPlaying) {
                            ctrl.pause()
                            showHud("Paused")
                        } else {
                            ctrl.play()
                            showHud("Playing")
                        }
                    }
                }
                return true
            }

            override fun onScroll(
                e1: MotionEvent?,
                e2: MotionEvent,
                distanceX: Float,
                distanceY: Float
            ): Boolean {
                if (isScreenLocked || e1 == null || activeGesture == GestureMode.HOLD_2X) return true
                val w = playerView.width.coerceAtLeast(1).toFloat()
                val h = playerView.height.coerceAtLeast(1).toFloat()

                if (e1.x < edgeMarginPx || e1.x > w - edgeMarginPx) return false

                if (activeGesture == GestureMode.NONE) {
                    activeGesture = if (abs(e2.x - e1.x) > abs(e2.y - e1.y)) {
                        GestureMode.SEEK
                    } else if (e1.x < w / 2f) {
                        GestureMode.BRIGHTNESS
                    } else {
                        GestureMode.VOLUME
                    }
                }

                when (activeGesture) {
                    GestureMode.BRIGHTNESS -> {
                        val deltaRatio = (e1.y - e2.y) / (h * 0.65f)
                        val next = (startBrightness + deltaRatio).coerceIn(0.02f, 1.0f)
                        val lp = window.attributes
                        lp.screenBrightness = next
                        window.attributes = lp
                        showHudPersistent("Brightness  ${(next * 100).toInt()}%")
                    }
                    GestureMode.VOLUME -> {
                        val deltaRatio = (e1.y - e2.y) / (h * 0.65f)
                        val nextVol = (startVolumeFloat + deltaRatio * maxVol).toInt().coerceIn(0, maxVol)
                        audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, nextVol, 0)
                        val pct = (nextVol * 100) / maxVol
                        showHudPersistent("Volume  $pct%")
                    }
                    GestureMode.SEEK -> {
                        val ctrl = mediaController ?: return true
                        val dur = ctrl.duration
                        val deltaSec = ((e2.x - e1.x) / (w * 0.85f) * 90f).toLong()
                        val rawTarget = seekStartPosMs + deltaSec * 1000L
                        seekTargetPosMs = if (dur > 0) rawTarget.coerceIn(0L, dur) else rawTarget.coerceAtLeast(0L)
                        val sign = if (deltaSec >= 0) "+" else ""
                        showHudPersistent("${formatMs(seekTargetPosMs)}  (${sign}${deltaSec}s)")
                    }
                    else -> Unit
                }
                return true
            }
        })

        playerView.setOnTouchListener { _, event ->
            scaleDetector.onTouchEvent(event)
            if (!scaleDetector.isInProgress) {
                gestureDetector.onTouchEvent(event)
            }
            if (event.action == MotionEvent.ACTION_UP || event.action == MotionEvent.ACTION_CANCEL) {
                when (activeGesture) {
                    GestureMode.HOLD_2X -> {
                        mediaController?.setPlaybackSpeed(speedBeforeHold)
                        gestureHud.visibility = View.GONE
                    }
                    GestureMode.SEEK -> {
                        mediaController?.seekTo(seekTargetPosMs)
                        scheduleHideHud()
                    }
                    GestureMode.BRIGHTNESS, GestureMode.VOLUME -> {
                        scheduleHideHud()
                    }
                    else -> Unit
                }
                activeGesture = GestureMode.NONE
            }
            isScreenLocked
        }
    }

    private fun showHudPersistent(text: String) {
        uiHandler.removeCallbacks(hideHudRunnable)
        gestureHud.text = text
        gestureHud.visibility = View.VISIBLE
    }

    private fun showHud(text: String) {
        showHudPersistent(text)
        scheduleHideHud()
    }

    private fun scheduleHideHud() {
        uiHandler.removeCallbacks(hideHudRunnable)
        uiHandler.postDelayed(hideHudRunnable, 750L)
    }

    private fun setupButtons() {
        findViewById<MaterialButton>(R.id.backBtn).setOnClickListener { finish() }

        dspBtn.setOnClickListener {
            StudioAudioEngine.showMasteringConsole(this) {
                dspBtn.text = StudioAudioEngine.currentMode.label
            }
        }

        bgPlayBtn.setOnClickListener {
            backgroundPlayEnabled = !backgroundPlayEnabled
            updateUiStates()
            val msg = if (backgroundPlayEnabled) "Background Play ON" else "Background Play OFF"
            showHud(msg)
        }

        findViewById<MaterialButton>(R.id.tracksBtn).setOnClickListener {
            showTracksAndSubtitleStyleDialog()
        }

        nightDimBtn.setOnClickListener {
            nightDimLevel = (nightDimLevel + 1) % 3
            when (nightDimLevel) {
                0 -> {
                    nightDimOverlay.setBackgroundColor(Color.TRANSPARENT)
                    nightDimBtn.text = "Dim: OFF"
                }
                1 -> {
                    nightDimOverlay.setBackgroundColor(Color.parseColor("#4D180C00"))
                    nightDimBtn.text = "Dim: 30%"
                }
                2 -> {
                    nightDimOverlay.setBackgroundColor(Color.parseColor("#8C080400"))
                    nightDimBtn.text = "Dim: 55%"
                }
            }
        }

        skipSilenceBtn.setOnClickListener {
            val next = !PlaybackService.skipSilence
            PlaybackService.setSkipSilenceEnabled(next)
            updateUiStates()
            showHud(if (next) "Skip Silence ON" else "Skip Silence OFF")
        }

        findViewById<MaterialButton>(R.id.sleepBtn).setOnClickListener {
            showSleepTimerDialog()
        }

        abLoopBtn.setOnClickListener {
            val ctrl = mediaController ?: return@setOnClickListener
            when {
                abPointA < 0L -> {
                    abPointA = ctrl.currentPosition
                    abLoopBtn.text = "A -> B"
                    showHud("Loop Point A Set")
                }
                abPointB < 0L -> {
                    if (ctrl.currentPosition > abPointA + 500L) {
                        abPointB = ctrl.currentPosition
                        abLoopBtn.text = "A-B ON"
                        abLoopBtn.setBackgroundColor(0xFF38BDF8.toInt())
                        abLoopBtn.setTextColor(0xFF05070E.toInt())
                        showHud("A-B Loop Active")
                    } else {
                        Toast.makeText(this, "Point B, Point A ke baad set karein", Toast.LENGTH_SHORT).show()
                    }
                }
                else -> {
                    clearAbLoop()
                    showHud("A-B Loop Cleared")
                }
            }
        }

        audioModeBtn.setOnClickListener {
            audioOnlyMode = !audioOnlyMode
            audioOverlay.visibility = if (audioOnlyMode) View.VISIBLE else View.GONE
            audioModeBtn.text = if (audioOnlyMode) "Video Mode" else "Audio Only"
            if (audioOnlyMode) playerView.showController()
        }

        findViewById<MaterialButton>(R.id.pipBtn).setOnClickListener {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                audioOnlyMode = false
                audioOverlay.visibility = View.GONE
                enterPictureInPictureMode(PictureInPictureParams.Builder().build())
            }
        }

        speedBtn.setOnClickListener {
            speedIndex = (speedIndex + 1) % speeds.size
            val newSpeed = speeds[speedIndex]
            mediaController?.setPlaybackSpeed(newSpeed)
            speedBtn.text = "${newSpeed}x"
            showHud("Speed: ${newSpeed}x")
        }

        loopBtn.setOnClickListener {
            isLooping = !isLooping
            mediaController?.repeatMode = if (isLooping) Player.REPEAT_MODE_ONE else Player.REPEAT_MODE_OFF
            loopBtn.text = if (isLooping) "Loop: ON" else "Loop: OFF"
        }

        resizeBtn.setOnClickListener {
            resizeIndex = (resizeIndex + 1) % 3
            when (resizeIndex) {
                0 -> {
                    playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_FIT
                    resizeBtn.text = "Fit"
                }
                1 -> {
                    playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_ZOOM
                    resizeBtn.text = "Zoom"
                }
                2 -> {
                    playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_FILL
                    resizeBtn.text = "Fill"
                }
            }
        }

        findViewById<MaterialButton>(R.id.lockScreenBtn).setOnClickListener { setScreenLock(true) }
        unlockScreenBtn.setOnClickListener { setScreenLock(false) }

        findViewById<MaterialButton>(R.id.rotateBtn).setOnClickListener {
            requestedOrientation = if (resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE) {
                ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
            } else {
                ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE
            }
        }
    }

    private fun clearAbLoop() {
        abPointA = -1L
        abPointB = -1L
        abLoopBtn.text = "A-B"
        abLoopBtn.setBackgroundColor(0xFF1E293B.toInt())
        abLoopBtn.setTextColor(0xFFFFFFFF.toInt())
    }

    private fun updateUiStates() {
        dspBtn.text = StudioAudioEngine.currentMode.label
        bgPlayBtn.text = if (backgroundPlayEnabled) "BG: ON" else "BG: OFF"
        bgPlayBtn.setBackgroundColor(if (backgroundPlayEnabled) 0xFF818CF8.toInt() else 0xFF1E293B.toInt())
        bgPlayBtn.setTextColor(if (backgroundPlayEnabled) 0xFF05070E.toInt() else 0xFFFFFFFF.toInt())

        val skip = PlaybackService.skipSilence
        skipSilenceBtn.text = if (skip) "Silence: ON" else "Silence: OFF"
        skipSilenceBtn.setBackgroundColor(if (skip) 0xFF38BDF8.toInt() else 0xFF1E293B.toInt())
        skipSilenceBtn.setTextColor(if (skip) 0xFF05070E.toInt() else 0xFFFFFFFF.toInt())
    }

    private fun setScreenLock(locked: Boolean) {
        isScreenLocked = locked
        topBar.visibility = if (locked) View.GONE else View.VISIBLE
        bottomControls.visibility = if (locked) View.GONE else View.VISIBLE
        unlockScreenBtn.visibility = if (locked) View.VISIBLE else View.GONE
        playerView.useController = !locked
        if (locked) playerView.hideController()
    }

    private fun showSleepTimerDialog() {
        val options = arrayOf("Turn OFF", "5 Minutes", "15 Minutes", "30 Minutes", "45 Minutes", "60 Minutes", "90 Minutes")
        val mins = intArrayOf(0, 5, 15, 30, 45, 60, 90)
        AlertDialog.Builder(this)
            .setTitle("Background Sleep Timer")
            .setItems(options) { _, which ->
                val m = mins[which]
                PlaybackService.setSleepTimerMinutes(m)
                showHud(if (m == 0) "Sleep Timer OFF" else "Sleep: ${m}m")
            }
            .show()
    }

    private fun showTracksAndSubtitleStyleDialog() {
        val ctrl = mediaController ?: return
        val actions = mutableListOf<String>()
        val handlers = mutableListOf<() -> Unit>()

        actions.add("+ External Subtitle (.SRT / .VTT / .ASS) Load Karein")
        handlers.add { pickSubtitleLauncher.launch(arrayOf("*/*")) }

        actions.add("Subtitle Size Badlein (Current: ${(subScale * 100).toInt()}%)")
        handlers.add {
            subScale = when {
                subScale < 1.0f -> 1.0f
                subScale < 1.3f -> 1.35f
                else -> 0.8f
            }
            applySubtitleStyle()
            showHud("Subtitle Size: ${(subScale * 100).toInt()}%")
        }

        actions.add("Subtitle Color Badlein (White / Yellow / Cyan)")
        handlers.add {
            subColor = when (subColor) {
                Color.WHITE -> Color.YELLOW
                Color.YELLOW -> Color.parseColor("#38BDF8")
                else -> Color.WHITE
            }
            applySubtitleStyle()
            showHud("Subtitle Color Updated")
        }

        actions.add("Subtitles OFF Karein")
        handlers.add {
            ctrl.trackSelectionParameters = ctrl.trackSelectionParameters.buildUpon()
                .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, true)
                .build()
            showHud("Subtitles OFF")
        }

        val tracks = ctrl.currentTracks
        for (group in tracks.groups) {
            if (group.type == C.TRACK_TYPE_TEXT) {
                for (i in 0 until group.length) {
                    val fmt = group.getTrackFormat(i)
                    val label = fmt.label ?: fmt.language ?: "Subtitle ${i + 1}"
                    val activeTag = if (group.isTrackSelected(i)) " [ACTIVE]" else ""
                    actions.add("Subtitle: $label$activeTag")
                    handlers.add {
                        ctrl.trackSelectionParameters = ctrl.trackSelectionParameters.buildUpon()
                            .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, false)
                            .setOverrideForType(TrackSelectionOverride(group.mediaTrackGroup, i))
                            .build()
                        showHud("Subtitle: $label")
                    }
                }
            } else if (group.type == C.TRACK_TYPE_AUDIO) {
                for (i in 0 until group.length) {
                    val fmt = group.getTrackFormat(i)
                    val codec = shortCodecName(fmt.sampleMimeType)
                    val ch = if (fmt.channelCount == 6) "5.1" else "${fmt.channelCount}ch"
                    val label = "${fmt.label ?: fmt.language ?: "Track ${i + 1}"} ($codec $ch)"
                    val activeTag = if (group.isTrackSelected(i)) " [ACTIVE]" else ""
                    actions.add("Audio: $label$activeTag")
                    handlers.add {
                        ctrl.trackSelectionParameters = ctrl.trackSelectionParameters.buildUpon()
                            .setTrackTypeDisabled(C.TRACK_TYPE_AUDIO, false)
                            .setOverrideForType(TrackSelectionOverride(group.mediaTrackGroup, i))
                            .build()
                        showHud("Audio: $label")
                    }
                }
            }
        }

        AlertDialog.Builder(this)
            .setTitle("Subtitles, Styling & Audio Tracks")
            .setItems(actions.toTypedArray()) { _, which -> handlers[which]() }
            .setNegativeButton("Close", null)
            .show()
    }

    private fun applySubtitleStyle() {
        playerView.subtitleView?.apply {
            setStyle(
                CaptionStyleCompat(
                    subColor,
                    Color.parseColor("#80000000"),
                    Color.TRANSPARENT,
                    CaptionStyleCompat.EDGE_TYPE_OUTLINE,
                    Color.BLACK,
                    null
                )
            )
            setFractionalTextSize(SubtitleView.DEFAULT_TEXT_SIZE_FRACTION * subScale)
            setBottomPaddingFraction(0.08f)
        }
    }

    private fun attachExternalSubtitle(subUri: Uri) {
        val ctrl = mediaController ?: return
        val currentItem = ctrl.currentMediaItem ?: return
        val path = subUri.toString().lowercase()
        val mime = when {
            path.endsWith(".vtt") -> MimeTypes.TEXT_VTT
            path.endsWith(".ass") || path.endsWith(".ssa") -> MimeTypes.TEXT_SSA
            else -> MimeTypes.APPLICATION_SUBRIP
        }
        val subConfig = MediaItem.SubtitleConfiguration.Builder(subUri)
            .setMimeType(mime)
            .setLanguage("en")
            .setSelectionFlags(C.SELECTION_FLAG_DEFAULT)
            .build()

        val pos = ctrl.currentPosition
        val wasPlaying = ctrl.isPlaying
        val idx = ctrl.currentMediaItemIndex
        val updatedItem = currentItem.buildUpon()
            .setSubtitleConfigurations(listOf(subConfig))
            .build()

        ctrl.trackSelectionParameters = ctrl.trackSelectionParameters.buildUpon()
            .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, false)
            .build()
        ctrl.replaceMediaItem(idx, updatedItem)
        ctrl.seekTo(idx, pos)
        if (wasPlaying) ctrl.play()
        showHud("External Subtitle Loaded")
    }

    private fun updateCodecInfoBadge(tracks: Tracks) {
        var videoPart = ""
        var audioPart = ""
        var hasVideoTrack = false

        for (group in tracks.groups) {
            if (!group.isSelected) continue
            for (i in 0 until group.length) {
                if (!group.isTrackSelected(i)) continue
                val fmt = group.getTrackFormat(i)
                if (group.type == C.TRACK_TYPE_VIDEO) {
                    hasVideoTrack = true
                    val res = when {
                        fmt.height >= 2160 -> "4K"
                        fmt.height >= 1440 -> "2K"
                        fmt.height >= 1080 -> "1080p"
                        fmt.height >= 720 -> "720p"
                        fmt.height > 0 -> "${fmt.height}p"
                        else -> "VIDEO"
                    }
                    videoPart = "$res ${shortCodecName(fmt.sampleMimeType)}"
                } else if (group.type == C.TRACK_TYPE_AUDIO) {
                    val codec = shortCodecName(fmt.sampleMimeType)
                    val sr = if (fmt.sampleRate > 0) "${fmt.sampleRate / 1000}kHz" else ""
                    val ch = when (fmt.channelCount) {
                        6 -> "5.1"
                        8 -> "7.1"
                        2 -> "Stereo"
                        1 -> "Mono"
                        else -> ""
                    }
                    val bitDepth = when (fmt.pcmEncoding) {
                        C.ENCODING_PCM_24BIT, C.ENCODING_PCM_24BIT_BIG_ENDIAN -> "24-bit"
                        C.ENCODING_PCM_32BIT, C.ENCODING_PCM_FLOAT -> "32-bit"
                        else -> ""
                    }
                    audioPart = listOf(codec, bitDepth, sr, ch).filter { it.isNotEmpty() }.joinToString(" ")
                }
            }
        }

        val combined = listOf(videoPart, audioPart).filter { it.isNotEmpty() }.joinToString("  •  ")
        codecBadge.text = if (combined.isNotEmpty()) combined else "32-bit Float Hi-Res Engine"
        audioOverlayMeta.text = "$combined  |  ${StudioAudioEngine.currentMode.label}"

        if (!hasVideoTrack && audioPart.isNotEmpty()) {
            audioOverlay.visibility = View.VISIBLE
        } else if (!audioOnlyMode) {
            audioOverlay.visibility = View.GONE
        }
    }

    private fun shortCodecName(mime: String?): String {
        return when (mime?.lowercase()) {
            "video/hevc" -> "HEVC"
            "video/avc" -> "H.264"
            "video/x-vnd.on2.vp9" -> "VP9"
            "video/av01" -> "AV1"
            "audio/eac3", "audio/eac3-joc" -> "EAC3"
            "audio/ac3" -> "AC3"
            "audio/vnd.dts", "audio/vnd.dts.hd" -> "DTS"
            "audio/true-hd" -> "TrueHD"
            "audio/flac" -> "FLAC"
            "audio/alac" -> "ALAC"
            "audio/raw" -> "WAV/PCM"
            "audio/opus" -> "Opus"
            "audio/mp4a-latm" -> "AAC"
            "audio/mpeg" -> "MP3"
            "audio/vorbis" -> "Vorbis"
            else -> mime?.substringAfter("/")?.uppercase() ?: "MEDIA"
        }
    }

    private fun saveResumePosition(ctrl: MediaController?) {
        val itemUri = ctrl?.currentMediaItem?.localConfiguration?.uri?.toString() ?: return
        val pos = ctrl.currentPosition
        val dur = ctrl.duration
        val prefs = getSharedPreferences("ultraplayer_resume", Context.MODE_PRIVATE)
        if (dur > 15_000L && pos > 5_000L && pos < dur - 8_000L) {
            prefs.edit().putLong(itemUri, pos).apply()
        } else if (dur > 0L && pos >= dur - 8_000L) {
            prefs.edit().remove(itemUri).apply()
        }
    }

    private fun getSavedResumePosition(uri: Uri): Long {
        val prefs = getSharedPreferences("ultraplayer_resume", Context.MODE_PRIVATE)
        return prefs.getLong(uri.toString(), 0L)
    }

    override fun onStart() {
        super.onStart()
        uiHandler.post(tickerRunnable)
        val sessionToken = SessionToken(this, ComponentName(this, PlaybackService::class.java))
        controllerFuture = MediaController.Builder(this, sessionToken).buildAsync()
        controllerFuture?.addListener({
            try {
                val controller = controllerFuture?.get() ?: return@addListener
                mediaController = controller
                playerView.player = controller

                controller.addListener(object : Player.Listener {
                    override fun onMediaItemTransition(mediaItem: MediaItem?, reason: Int) {
                        val t = mediaItem?.mediaMetadata?.title?.toString()
                        if (!t.isNullOrEmpty()) {
                            playerTitle.text = t
                            audioOverlayTitle.text = t
                        }
                        clearAbLoop()
                    }

                    override fun onTracksChanged(tracks: Tracks) {
                        updateCodecInfoBadge(tracks)
                    }
                })

                if (shouldLoadQueue && queueUris.isNotEmpty()) {
                    loadQueueIntoController(controller)
                } else {
                    val existingTitle = controller.mediaMetadata.title?.toString()
                    if (!existingTitle.isNullOrEmpty()) {
                        playerTitle.text = existingTitle
                        audioOverlayTitle.text = existingTitle
                    }
                    updateCodecInfoBadge(controller.currentTracks)
                }
            } catch (e: Exception) {
                Toast.makeText(this, "Player error: ${e.message}", Toast.LENGTH_SHORT).show()
            }
        }, ContextCompat.getMainExecutor(this))
    }

    private fun loadQueueIntoController(controller: MediaController) {
        saveResumePosition(controller)
        val items = queueUris.mapIndexed { i, uri ->
            val title = queueTitles.getOrElse(i) { "Media ${i + 1}" }
            MediaItem.Builder()
                .setUri(uri)
                .setMediaMetadata(MediaMetadata.Builder().setTitle(title).build())
                .build()
        }
        val resumeMs = getSavedResumePosition(queueUris[startIndex])
        controller.setMediaItems(items, startIndex, resumeMs)
        controller.prepare()
        controller.play()
        if (resumeMs > 5_000L) {
            showHud("Resumed from ${formatMs(resumeMs)}")
        }
        shouldLoadQueue = false
    }

    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: Configuration
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        val vis = if (isInPictureInPictureMode || isScreenLocked) View.GONE else View.VISIBLE
        topBar.visibility = vis
        bottomControls.visibility = vis
        playerView.useController = !isInPictureInPictureMode && !isScreenLocked
    }

    override fun onStop() {
        super.onStop()
        uiHandler.removeCallbacks(tickerRunnable)
        uiHandler.removeCallbacks(hideHudRunnable)
        saveResumePosition(mediaController)
        val isInPip = Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && isInPictureInPictureMode
        if (!backgroundPlayEnabled && !isInPip && !isChangingConfigurations) {
            mediaController?.pause()
        }
        playerView.player = null
        controllerFuture?.let { MediaController.releaseFuture(it) }
        controllerFuture = null
        mediaController = null
    }

    private fun formatMs(ms: Long): String {
        val totalSec = (ms / 1000L).coerceAtLeast(0L)
        val h = totalSec / 3600
        val m = (totalSec % 3600) / 60
        val s = totalSec % 60
        return if (h > 0) String.format("%d:%02d:%02d", h, m, s) else String.format("%02d:%02d", m, s)
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/myapps/ultraplayer/MainActivity.kt
package com.myapps.ultraplayer

import android.Manifest
import android.app.AlertDialog
import android.content.ComponentName
import android.content.ContentUris
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.Typeface
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.text.Editable
import android.text.TextWatcher
import android.view.View
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import androidx.media3.session.MediaController
import androidx.media3.session.SessionToken
import com.google.android.material.bottomnavigation.BottomNavigationView
import com.google.android.material.button.MaterialButton
import com.google.android.material.card.MaterialCardView
import com.google.android.material.switchmaterial.SwitchMaterial
import com.google.common.util.concurrent.ListenableFuture
import java.util.concurrent.Executors

class MainActivity : AppCompatActivity() {

    private val scanExecutor = Executors.newSingleThreadExecutor()

    private lateinit var headerSoundMode: TextView
    private lateinit var tabVideos: View
    private lateinit var tabAudio: View
    private lateinit var tabDsp: View

    private lateinit var videoSearchInput: EditText
    private lateinit var folderChipsContainer: LinearLayout
    private lateinit var videoCountText: TextView
    private lateinit var videoEmptyText: TextView
    private lateinit var videoListContainer: LinearLayout

    private lateinit var audioSearchInput: EditText
    private lateinit var audioCountText: TextView
    private lateinit var audioEmptyText: TextView
    private lateinit var audioListContainer: LinearLayout

    private lateinit var bgPlaySwitch: SwitchMaterial
    private lateinit var skipSilenceSwitch: SwitchMaterial
    private lateinit var sleepStatusToolsText: TextView

    private lateinit var miniPlayerCard: MaterialCardView
    private lateinit var miniPlayerTitle: TextView
    private lateinit var miniNextBtn: MaterialButton
    private lateinit var miniPlayPauseBtn: MaterialButton
    private lateinit var miniStopBtn: MaterialButton

    private var controllerFuture: ListenableFuture<MediaController>? = null
    private var mediaController: MediaController? = null

    private data class MediaEntry(
        val title: String,
        val uri: Uri,
        val folder: String,
        val durationMs: Long,
        val sizeBytes: Long,
        val badge: String
    )

    private var allVideos: List<MediaEntry> = emptyList()
    private var filteredVideos: List<MediaEntry> = emptyList()
    private var selectedVideoFolder: String = "ALL"

    private var allAudio: List<MediaEntry> = emptyList()
    private var filteredAudio: List<MediaEntry> = emptyList()

    private val pickAnyMediaLauncher = registerForActivityResult(
        ActivityResultContracts.OpenDocument()
    ) { uri: Uri? ->
        if (uri != null) {
            try {
                contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            } catch (_: Exception) {}
            openSingleInPlayer(uri, getFileNameFromUri(uri))
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        bindViews()
        setupNavigation()
        setupVideoTab()
        setupAudioTab()
        setupDspTab()
        requestMediaPermissions()
    }

    override fun onStart() {
        super.onStart()
        connectMiniPlayer()
        updateHeaderMode()
        updateSleepToolsLabel()
    }

    override fun onStop() {
        super.onStop()
        controllerFuture?.let { MediaController.releaseFuture(it) }
        controllerFuture = null
        mediaController = null
    }

    private fun requestMediaPermissions() {
        val perms = mutableListOf<String>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_MEDIA_VIDEO) != PackageManager.PERMISSION_GRANTED) {
                perms.add(Manifest.permission.READ_MEDIA_VIDEO)
            }
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_MEDIA_AUDIO) != PackageManager.PERMISSION_GRANTED) {
                perms.add(Manifest.permission.READ_MEDIA_AUDIO)
            }
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                perms.add(Manifest.permission.POST_NOTIFICATIONS)
            }
        } else {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
                perms.add(Manifest.permission.READ_EXTERNAL_STORAGE)
            }
        }

        if (perms.isNotEmpty()) {
            ActivityCompat.requestPermissions(this, perms.toTypedArray(), 201)
        } else {
            scanAllMedia()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 201) {
            scanAllMedia()
        }
    }

    private fun bindViews() {
        headerSoundMode = findViewById(R.id.headerSoundMode)
        tabVideos = findViewById(R.id.tabVideos)
        tabAudio = findViewById(R.id.tabAudio)
        tabDsp = findViewById(R.id.tabDsp)

        videoSearchInput = findViewById(R.id.videoSearchInput)
        folderChipsContainer = findViewById(R.id.folderChipsContainer)
        videoCountText = findViewById(R.id.videoCountText)
        videoEmptyText = findViewById(R.id.videoEmptyText)
        videoListContainer = findViewById(R.id.videoListContainer)

        audioSearchInput = findViewById(R.id.audioSearchInput)
        audioCountText = findViewById(R.id.audioCountText)
        audioEmptyText = findViewById(R.id.audioEmptyText)
        audioListContainer = findViewById(R.id.audioListContainer)

        bgPlaySwitch = findViewById(R.id.bgPlaySwitch)
        skipSilenceSwitch = findViewById(R.id.skipSilenceSwitch)
        sleepStatusToolsText = findViewById(R.id.sleepStatusToolsText)

        miniPlayerCard = findViewById(R.id.miniPlayerCard)
        miniPlayerTitle = findViewById(R.id.miniPlayerTitle)
        miniNextBtn = findViewById(R.id.miniNextBtn)
        miniPlayPauseBtn = findViewById(R.id.miniPlayPauseBtn)
        miniStopBtn = findViewById(R.id.miniStopBtn)

        findViewById<MaterialButton>(R.id.quickPickFileBtn).setOnClickListener {
            pickAnyMediaLauncher.launch(arrayOf("*/*"))
        }
    }

    private fun setupNavigation() {
        val bottomNav = findViewById<BottomNavigationView>(R.id.bottomNav)
        bottomNav.setOnItemSelectedListener { item ->
            tabVideos.visibility = if (item.itemId == R.id.nav_videos) View.VISIBLE else View.GONE
            tabAudio.visibility = if (item.itemId == R.id.nav_audio) View.VISIBLE else View.GONE
            tabDsp.visibility = if (item.itemId == R.id.nav_dsp) View.VISIBLE else View.GONE
            if (item.itemId == R.id.nav_dsp) updateSleepToolsLabel()
            true
        }
    }

    private fun setupVideoTab() {
        findViewById<MaterialButton>(R.id.refreshVideosBtn).setOnClickListener { scanAllMedia() }
        videoSearchInput.addTextChangedListener(simpleTextWatcher { renderFilteredVideos() })
    }

    private fun setupAudioTab() {
        findViewById<MaterialButton>(R.id.refreshAudioBtn).setOnClickListener { scanAllMedia() }
        audioSearchInput.addTextChangedListener(simpleTextWatcher { renderFilteredAudio() })

        findViewById<MaterialButton>(R.id.playAllAudioBtn).setOnClickListener {
            if (filteredAudio.isNotEmpty()) openQueueInPlayer(filteredAudio, 0)
        }
        findViewById<MaterialButton>(R.id.shuffleAudioBtn).setOnClickListener {
            if (filteredAudio.isNotEmpty()) openQueueInPlayer(filteredAudio.shuffled(), 0)
        }
    }

    private fun setupDspTab() {
        val prefs = getSharedPreferences("ultraplayer_prefs", Context.MODE_PRIVATE)
        bgPlaySwitch.isChecked = prefs.getBoolean("bg_play_default", true)
        bgPlaySwitch.setOnCheckedChangeListener { _, checked ->
            prefs.edit().putBoolean("bg_play_default", checked).apply()
        }

        skipSilenceSwitch.isChecked = PlaybackService.skipSilence
        skipSilenceSwitch.setOnCheckedChangeListener { _, checked ->
            PlaybackService.setSkipSilenceEnabled(checked)
        }

        findViewById<MaterialButton>(R.id.modeCinemaBtn).setOnClickListener {
            StudioAudioEngine.selectMode(StudioAudioEngine.SoundMode.CINEMA_3D)
            updateHeaderMode()
            Toast.makeText(this, "Cinema 3D Theater Mode Active", Toast.LENGTH_SHORT).show()
        }
        findViewById<MaterialButton>(R.id.modeStudioBtn).setOnClickListener {
            StudioAudioEngine.selectMode(StudioAudioEngine.SoundMode.STUDIO_REF)
            updateHeaderMode()
            Toast.makeText(this, "Studio Reference Pure Hi-Res Active", Toast.LENGTH_SHORT).show()
        }
        findViewById<MaterialButton>(R.id.modeNightBtn).setOnClickListener {
            StudioAudioEngine.selectMode(StudioAudioEngine.SoundMode.NIGHT_THEATER)
            updateHeaderMode()
            Toast.makeText(this, "Night Theater Mode Active", Toast.LENGTH_SHORT).show()
        }
        findViewById<MaterialButton>(R.id.modeBassBtn).setOnClickListener {
            StudioAudioEngine.selectMode(StudioAudioEngine.SoundMode.DEEP_BASS)
            updateHeaderMode()
            Toast.makeText(this, "Club Deep Bass Mode Active", Toast.LENGTH_SHORT).show()
        }
        findViewById<MaterialButton>(R.id.openFullDspBtn).setOnClickListener {
            StudioAudioEngine.showMasteringConsole(this) { updateHeaderMode() }
        }

        findViewById<MaterialButton>(R.id.sleepTimerToolsBtn).setOnClickListener {
            val options = arrayOf("Turn OFF", "5 Minutes", "15 Minutes", "30 Minutes", "45 Minutes", "60 Minutes", "90 Minutes")
            val mins = intArrayOf(0, 5, 15, 30, 45, 60, 90)
            AlertDialog.Builder(this)
                .setTitle("Background Sleep Timer")
                .setItems(options) { _, which ->
                    PlaybackService.setSleepTimerMinutes(mins[which])
                    updateSleepToolsLabel()
                }
                .show()
        }

        findViewById<MaterialButton>(R.id.streamUrlToolsBtn).setOnClickListener {
            val input = EditText(this).apply {
                hint = "https://... (.mp4, .mkv, .flac, .m3u8, .mpd)"
                setSingleLine(true)
            }
            AlertDialog.Builder(this)
                .setTitle("Direct Stream URL Play Karein")
                .setView(input)
                .setPositiveButton("Play") { _, _ ->
                    val url = input.text.toString().trim()
                    if (url.isNotEmpty()) openSingleInPlayer(Uri.parse(url), "Direct Stream")
                }
                .setNegativeButton("Cancel", null)
                .show()
        }
    }

    private fun updateHeaderMode() {
        headerSoundMode.text = "DSP: ${StudioAudioEngine.currentMode.label}  |  32-bit Hi-Res + EAC3/DTS"
    }

    private fun updateSleepToolsLabel() {
        val rem = PlaybackService.getRemainingSleepMs()
        sleepStatusToolsText.text = if (rem > 0L) {
            "Sleep Timer Active: ${(rem / 60_000L) + 1} min bache hain"
        } else {
            "Sleep Timer: OFF"
        }
    }

    private fun scanAllMedia() {
        scanExecutor.execute {
            val videos = queryPhoneVideos()
            val audios = queryPhoneAudio()
            runOnUiThread {
                allVideos = videos
                allAudio = audios
                renderFolderChips()
                renderFilteredVideos()
                renderFilteredAudio()
            }
        }
    }

    private fun queryPhoneVideos(): List<MediaEntry> {
        val list = mutableListOf<MediaEntry>()
        val projection = arrayOf(
            MediaStore.Video.Media._ID,
            MediaStore.Video.Media.DISPLAY_NAME,
            MediaStore.Video.Media.BUCKET_DISPLAY_NAME,
            MediaStore.Video.Media.DURATION,
            MediaStore.Video.Media.SIZE,
            MediaStore.Video.Media.HEIGHT
        )
        try {
            contentResolver.query(
                MediaStore.Video.Media.EXTERNAL_CONTENT_URI,
                projection,
                null,
                null,
                "${MediaStore.Video.Media.DATE_MODIFIED} DESC"
            )?.use { c ->
                val idCol = c.getColumnIndexOrThrow(MediaStore.Video.Media._ID)
                val nameCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.DISPLAY_NAME)
                val bucketCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.BUCKET_DISPLAY_NAME)
                val durCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.DURATION)
                val sizeCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.SIZE)
                val hCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.HEIGHT)
                while (c.moveToNext()) {
                    val id = c.getLong(idCol)
                    val name = c.getString(nameCol) ?: "Video"
                    val folder = c.getString(bucketCol) ?: "Storage"
                    val dur = c.getLong(durCol)
                    val size = c.getLong(sizeCol)
                    val h = c.getInt(hCol)
                    val ext = name.substringAfterLast('.', "VID").uppercase()
                    val res = when {
                        h >= 2160 -> "4K"
                        h >= 1440 -> "2K"
                        h >= 1080 -> "1080p"
                        h >= 720 -> "720p"
                        else -> ""
                    }
                    val badge = listOf(res, ext).filter { it.isNotEmpty() }.joinToString(" ")
                    val uri = ContentUris.withAppendedId(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, id)
                    list.add(MediaEntry(name, uri, folder, dur, size, badge))
                }
            }
        } catch (_: Exception) {}
        return list
    }

    private fun queryPhoneAudio(): List<MediaEntry> {
        val list = mutableListOf<MediaEntry>()
        val projection = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.DISPLAY_NAME,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.SIZE
        )
        try {
            contentResolver.query(
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                projection,
                "${MediaStore.Audio.Media.SIZE} > 20000",
                null,
                "${MediaStore.Audio.Media.DATE_MODIFIED} DESC"
            )?.use { c ->
                val idCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
                val nameCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DISPLAY_NAME)
                val artistCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)
                val durCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)
                val sizeCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media.SIZE)
                while (c.moveToNext()) {
                    val id = c.getLong(idCol)
                    val name = c.getString(nameCol) ?: "Audio"
                    val artist = c.getString(artistCol)?.takeIf { it != "<unknown>" } ?: "Music"
                    val dur = c.getLong(durCol)
                    val size = c.getLong(sizeCol)
                    val ext = name.substringAfterLast('.', "AUD").uppercase()
                    val hiResTag = if (ext in listOf("FLAC", "WAV", "ALAC", "APE", "DSF")) "HI-RES $ext" else ext
                    val uri = ContentUris.withAppendedId(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, id)
                    list.add(MediaEntry(name, uri, artist, dur, size, hiResTag))
                }
            }
        } catch (_: Exception) {}
        return list
    }

    private fun renderFolderChips() {
        folderChipsContainer.removeAllViews()
        val rawFolders = allVideos.map { it.folder }.distinct().sortedWith(
            compareByDescending<String> { it.equals("UltraMedia", ignoreCase = true) }
                .thenBy { it.lowercase() }
        )
        val folders = listOf("ALL") + rawFolders

        for (folder in folders) {
            val isSelected = selectedVideoFolder == folder
            val btn = MaterialButton(this).apply {
                text = if (folder == "ALL") "All (${allVideos.size})" else folder
                textSize = 12f
                insetTop = 0
                insetBottom = 0
                setBackgroundColor(Color.parseColor(if (isSelected) "#38BDF8" else "#151E31"))
                setTextColor(Color.parseColor(if (isSelected) "#05070E" else "#E2E8F0"))
                val lp = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.WRAP_CONTENT,
                    (36 * resources.displayMetrics.density).toInt()
                )
                lp.marginEnd = 16
                layoutParams = lp
                setOnClickListener {
                    selectedVideoFolder = folder
                    renderFolderChips()
                    renderFilteredVideos()
                }
            }
            folderChipsContainer.addView(btn)
        }
    }

    private fun renderFilteredVideos() {
        val q = videoSearchInput.text.toString().trim().lowercase()
        filteredVideos = allVideos.filter { v ->
            val matchFolder = selectedVideoFolder == "ALL" || v.folder == selectedVideoFolder
            val matchQ = q.isEmpty() || v.title.lowercase().contains(q) || v.folder.lowercase().contains(q)
            matchFolder && matchQ
        }

        videoCountText.text = "Videos (${filteredVideos.size})"
        videoEmptyText.visibility = if (filteredVideos.isEmpty()) View.VISIBLE else View.GONE
        videoListContainer.removeAllViews()

        val resumePrefs = getSharedPreferences("ultraplayer_resume", Context.MODE_PRIVATE)
        filteredVideos.take(150).forEachIndexed { idx, entry ->
            val savedMs = resumePrefs.getLong(entry.uri.toString(), 0L)
            val resumeNote = if (savedMs > 5000L) "  •  Resume ${formatMs(savedMs)}" else ""
            val meta = "${entry.badge}  |  ${formatMs(entry.durationMs)}  |  ${formatSize(entry.sizeBytes)}  |  ${entry.folder}$resumeNote"
            videoListContainer.addView(
                buildMediaCard(entry.title, meta, "#38BDF8") {
                    openQueueInPlayer(filteredVideos, idx)
                }
            )
        }
    }

    private fun renderFilteredAudio() {
        val q = audioSearchInput.text.toString().trim().lowercase()
        filteredAudio = allAudio.filter { a ->
            q.isEmpty() || a.title.lowercase().contains(q) || a.folder.lowercase().contains(q)
        }

        audioCountText.text = "Audio Tracks (${filteredAudio.size})"
        audioEmptyText.visibility = if (filteredAudio.isEmpty()) View.VISIBLE else View.GONE
        audioListContainer.removeAllViews()

        filteredAudio.take(200).forEachIndexed { idx, entry ->
            val accent = if (entry.badge.startsWith("HI-RES")) "#34D399" else "#818CF8"
            val meta = "${entry.badge}  |  ${formatMs(entry.durationMs)}  |  ${formatSize(entry.sizeBytes)}  |  ${entry.folder}"
            audioListContainer.addView(
                buildMediaCard(entry.title, meta, accent) {
                    openQueueInPlayer(filteredAudio, idx)
                }
            )
        }
    }

    private fun buildMediaCard(title: String, meta: String, accentHex: String, onClick: () -> Unit): View {
        val card = MaterialCardView(this).apply {
            setCardBackgroundColor(Color.parseColor("#111827"))
            radius = 28f
            val lp = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
            lp.bottomMargin = 18
            layoutParams = lp
            setOnClickListener { onClick() }
        }
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(34, 24, 34, 24)
        }
        val titleTv = TextView(this).apply {
            text = title
            setTextColor(Color.parseColor("#F8FAFC"))
            textSize = 14f
            maxLines = 2
            setTypeface(null, Typeface.BOLD)
        }
        val metaTv = TextView(this).apply {
            text = meta
            setTextColor(Color.parseColor(accentHex))
            textSize = 11.5f
            setPadding(0, 8, 0, 0)
        }
        box.addView(titleTv)
        box.addView(metaTv)
        card.addView(box)
        return card
    }

    private fun connectMiniPlayer() {
        val sessionToken = SessionToken(this, ComponentName(this, PlaybackService::class.java))
        controllerFuture = MediaController.Builder(this, sessionToken).buildAsync()
        controllerFuture?.addListener({
            try {
                val controller = controllerFuture?.get() ?: return@addListener
                mediaController = controller
                updateMiniPlayerUi(controller)

                controller.addListener(object : Player.Listener {
                    override fun onIsPlayingChanged(isPlaying: Boolean) { updateMiniPlayerUi(controller) }
                    override fun onMediaItemTransition(mediaItem: MediaItem?, reason: Int) { updateMiniPlayerUi(controller) }
                    override fun onPlaybackStateChanged(playbackState: Int) { updateMiniPlayerUi(controller) }
                })

                miniPlayerCard.setOnClickListener { startActivity(Intent(this, PlayerActivity::class.java)) }
                miniNextBtn.setOnClickListener { if (controller.hasNextMediaItem()) controller.seekToNextMediaItem() }
                miniPlayPauseBtn.setOnClickListener { if (controller.isPlaying) controller.pause() else controller.play() }
                miniStopBtn.setOnClickListener {
                    controller.stop()
                    controller.clearMediaItems()
                    miniPlayerCard.visibility = View.GONE
                }
            } catch (_: Exception) {}
        }, ContextCompat.getMainExecutor(this))
    }

    private fun updateMiniPlayerUi(controller: MediaController) {
        if (controller.mediaItemCount > 0 && controller.playbackState != Player.STATE_IDLE) {
            miniPlayerCard.visibility = View.VISIBLE
            miniPlayerTitle.text = controller.mediaMetadata.title?.toString() ?: "Background Playing"
            miniPlayPauseBtn.text = if (controller.isPlaying) "Pause" else "Play"
            miniNextBtn.visibility = if (controller.hasNextMediaItem()) View.VISIBLE else View.GONE
        } else {
            miniPlayerCard.visibility = View.GONE
        }
    }

    private fun openSingleInPlayer(uri: Uri, title: String) {
        val intent = Intent(this, PlayerActivity::class.java).apply {
            putExtra("MEDIA_URI", uri.toString())
            putExtra("MEDIA_TITLE", title)
        }
        startActivity(intent)
    }

    private fun openQueueInPlayer(entries: List<MediaEntry>, startIdx: Int) {
        val capped = entries.take(150)
        val safeIdx = startIdx.coerceIn(0, (capped.size - 1).coerceAtLeast(0))
        val intent = Intent(this, PlayerActivity::class.java).apply {
            putStringArrayListExtra("MEDIA_URIS", ArrayList(capped.map { it.uri.toString() }))
            putStringArrayListExtra("MEDIA_TITLES", ArrayList(capped.map { it.title }))
            putExtra("START_INDEX", safeIdx)
        }
        startActivity(intent)
    }

    private fun getFileNameFromUri(uri: Uri): String {
        contentResolver.query(uri, null, null, null, null)?.use { c ->
            val idx = c.getColumnIndex(OpenableColumns.DISPLAY_NAME)
            if (idx >= 0 && c.moveToFirst()) return c.getString(idx) ?: "Media"
        }
        return uri.lastPathSegment ?: "Media"
    }

    private fun formatMs(ms: Long): String {
        val totalSec = (ms / 1000L).coerceAtLeast(0L)
        val h = totalSec / 3600
        val m = (totalSec % 3600) / 60
        val s = totalSec % 60
        return if (h > 0) String.format("%d:%02d:%02d", h, m, s) else String.format("%02d:%02d", m, s)
    }

    private fun formatSize(bytes: Long): String {
        val mb = bytes / (1024.0 * 1024.0)
        return if (mb >= 1024.0) String.format("%.2f GB", mb / 1024.0) else String.format("%.1f MB", mb)
    }

    private fun simpleTextWatcher(onChange: () -> Unit): TextWatcher {
        return object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) { onChange() }
            override fun afterTextChanged(s: Editable?) {}
        }
    }
}
EOF

git add . && git commit -m "Build UltraPlayer Pro v1.0" && git push
