rm -rf app
mkdir -p app/src/main/java/com/myapps/ultraplayer
mkdir -p app/src/main/res/layout app/src/main/res/drawable app/src/main/res/values app/src/main/res/menu app/src/main/res/color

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
        <item name="colorPrimary">#E72C30</item>
        <item name="colorOnPrimary">#FFFFFF</item>
        <item name="colorSecondary">#9D1D72</item>
        <item name="android:windowBackground">#07091A</item>
        <item name="android:statusBarColor">#07091A</item>
        <item name="android:navigationBarColor">#07091A</item>
    </style>
</resources>
EOF

cat << 'EOF' > app/src/main/res/color/nav_item_color.xml
<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:color="#E72C30" android:state_checked="true" />
    <item android:color="#8E92B2" />
</selector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_launcher.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path android:fillColor="#6A1051" android:pathData="M0,0h108v108h-108z" />
    <path android:fillColor="#9D1D72" android:pathData="M54,10 A44,44 0 1,1 53.9,10 Z" />
    <path android:fillColor="#FFFFFF" android:pathData="M42,30 L78,54 L42,78 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_mini_player.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="0"
        android:startColor="#7E1760"
        android:endColor="#9B1D6F"
        android:type="linear" />
    <corners android:radius="12dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_now_playing.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="270"
        android:startColor="#6B3D0B"
        android:centerColor="#261708"
        android:endColor="#07091A"
        android:type="linear" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_white_circle.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#FFFFFF" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_profile_circle.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <gradient
        android:angle="135"
        android:startColor="#A855F7"
        android:endColor="#EC4899"
        android:type="linear" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_search_pill.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#1C1E38" />
    <corners android:radius="10dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_album_placeholder.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="135"
        android:startColor="#3B1D38"
        android:endColor="#12162E"
        android:type="linear" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_home.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M10,20v-6h4v6h5v-8h3L12,3 2,12h3v8z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_search.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M15.5,14h-0.79l-0.28,-0.27C15.41,12.59 16,11.11 16,9.5 16,5.91 13.09,3 9.5,3S3,5.91 3,9.5 5.91,16 9.5,16c1.61,0 3.09,-0.59 4.23,-1.57l0.27,0.28v0.79l5,4.99L20.49,19l-4.99,-5zm-6,0C7.01,14 5,11.99 5,9.5S7.01,5 9.5,5 14,7.01 14,9.5 11.99,14 9.5,14z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_library.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M20,2H8c-1.1,0 -2,0.9 -2,2v12c0,1.1 0.9,2 2,2h12c1.1,0 2,-0.9 2,-2V4c0,-1.1 -0.9,-2 -2,-2zm-2,5h-3v5.5c0,1.38 -1.12,2.5 -2.5,2.5S10,13.88 10,12.5s1.12,-2.5 2.5,-2.5c0.57,0 1.08,0.19 1.5,0.51V5h4v2zM4,6H2v14c0,1.1 0.9,2 2,2h14v-2H4V6z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_settings.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M19.14,12.94c0.04,-0.3 0.06,-0.61 0.06,-0.94 0,-0.32 -0.02,-0.64 -0.07,-0.94l2.03,-1.58c0.18,-0.14 0.23,-0.41 0.12,-0.61l-1.92,-3.32c-0.12,-0.22 -0.37,-0.29 -0.59,-0.22l-2.39,0.96c-0.5,-0.38 -1.03,-0.7 -1.62,-0.94L14.4,2.81c-0.04,-0.24 -0.24,-0.41 -0.48,-0.41h-3.84c-0.24,0 -0.43,0.17 -0.47,0.41L9.25,5.35C8.66,5.59 8.12,5.92 7.63,6.29L5.24,5.33c-0.22,-0.08 -0.47,0 -0.59,0.22L2.74,8.87C2.62,9.08 2.66,9.34 2.86,9.48l2.03,1.58C4.84,11.36 4.8,11.69 4.8,12s0.02,0.64 0.07,0.94l-2.03,1.58c-0.18,0.14 -0.23,0.41 -0.12,0.61l1.92,3.32c0.12,0.22 0.37,0.29 0.59,0.22l2.39,-0.96c0.5,0.38 1.03,0.7 1.62,0.94l0.36,2.54c0.05,0.24 0.24,0.41 0.48,0.41h3.84c0.24,0 0.44,-0.17 0.47,-0.41l0.36,-2.54c0.59,-0.24 1.13,-0.56 1.62,-0.94l2.39,0.96c0.22,0.08 0.47,0 0.59,-0.22l1.92,-3.32c0.12,-0.22 0.07,-0.47 -0.12,-0.61l-2.01,-1.58zM12,15.6c-1.98,0 -3.6,-1.62 -3.6,-3.6s1.62,-3.6 3.6,-3.6 3.6,1.62 3.6,3.6 -1.62,3.6 -3.6,3.6z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_eq_wave.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M7,18h2V6H7v12zm4,4h2V2h-2v20zm-8,-8h2v-4H3v4zm12,4h2V6h-2v12zm4,-8v4h2v-4h-2z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_heart_outline.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M16.5,3c-1.74,0 -3.41,0.81 -4.5,2.09C10.91,3.81 9.24,3 7.5,3 4.42,3 2,5.42 2,8.5c0,3.78 3.4,6.86 8.55,11.54L12,21.35l1.45,-1.32C18.6,15.36 22,12.28 22,8.5 22,5.42 19.58,3 16.5,3zm-4.4,15.55l-0.1,0.1 -0.1,-0.1C7.14,14.24 4,11.39 4,8.5 4,6.5 5.5,5 7.5,5c1.54,0 3.04,0.99 3.57,2.36h1.87C13.46,5.99 14.96,5 16.5,5c2,0 3.5,1.5 3.5,3.5 0,2.89 -3.14,5.74 -7.9,10.05z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_heart_filled.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#E72C30" android:pathData="M12,21.35l-1.45,-1.32C5.4,15.36 2,12.28 2,8.5 2,5.42 4.42,3 7.5,3c1.74,0 3.41,0.81 4.5,2.09C13.09,3.81 14.76,3 16.5,3 19.58,3 22,5.42 22,8.5c0,3.78 -3.4,6.86 -8.55,11.54L12,21.35z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_more_vert.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M12,8c1.1,0 2,-0.9 2,-2s-0.9,-2 -2,-2 -2,0.9 -2,2 0.9,2 2,2zm0,2c-1.1,0 -2,0.9 -2,2s0.9,2 2,2 2,-0.9 2,-2 -0.9,-2 -2,-2zm0,6c-1.1,0 -2,0.9 -2,2s0.9,2 2,2 2,-0.9 2,-2 -0.9,-2 -2,-2z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_arrow_down.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="28dp"
    android:height="28dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M7.41,8.59L12,13.17l4.59,-4.58L18,10l-6,6 -6,-6 1.41,-1.41z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_play_dark.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="34dp"
    android:height="34dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#07091A" android:pathData="M8,5v14l11,-7z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_pause_dark.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="34dp"
    android:height="34dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#07091A" android:pathData="M6,19h4V5H6v14zm8,-14v14h4V5h-4z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_play_white.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="28dp"
    android:height="28dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M8,5v14l11,-7z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_pause_white.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="28dp"
    android:height="28dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M6,19h4V5H6v14zm8,-14v14h4V5h-4z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_skip_prev.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="30dp"
    android:height="30dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M6,6h2v12H6zm3.5,6l8.5,6V6z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_skip_next.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="30dp"
    android:height="30dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M6,18l8.5,-6L6,6v12zM16,6v12h2V6h-2z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_shuffle.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M10.59,9.17L5.41,4 4,5.41l5.17,5.17 1.42,-1.41zM14.5,4l2.04,2.04L4,18.59 5.41,20 17.96,7.46 20,9.5V4h-5.5zm0.33,9.41l-1.41,1.41 3.13,3.13L14.5,20H20v-5.5l-2.04,2.04 -3.13,-3.13z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_repeat.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#FFFFFF" android:pathData="M7,7h10v3l4,-4 -4,-4v3H5v6h2V7zm10,10H7v-3l-4,4 4,4v-3h12v-6h-2v4z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_music_note_art.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="96dp"
    android:height="96dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#E72C30" android:pathData="M12,3v10.55c-0.59,-0.34 -1.27,-0.55 -2,-0.55 -2.21,0 -4,1.79 -4,4s1.79,4 4,4 4,-1.79 4,-4V7h4V3h-6z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/menu/bottom_nav_menu.xml
<?xml version="1.0" encoding="utf-8"?>
<menu xmlns:android="http://schemas.android.com/apk/res/android">
    <item
        android:id="@+id/nav_home"
        android:icon="@drawable/ic_home"
        android:title="Home" />
    <item
        android:id="@+id/nav_search"
        android:icon="@drawable/ic_search"
        android:title="Search" />
    <item
        android:id="@+id/nav_library"
        android:icon="@drawable/ic_library"
        android:title="My Library" />
</menu>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#07091A"
    android:orientation="vertical">

    <!-- Main 3-Tab Content Area -->
    <FrameLayout
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1">

        <!-- TAB 1: HOME (GAANA STYLE) -->
        <LinearLayout
            android:id="@+id/tabHome"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:orientation="vertical"
            android:paddingHorizontal="16dp"
            android:paddingTop="14dp">

            <!-- Top Greeting Bar -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <TextView
                    android:layout_width="40dp"
                    android:layout_height="40dp"
                    android:background="@drawable/bg_profile_circle"
                    android:gravity="center"
                    android:text="U"
                    android:textColor="#FFFFFF"
                    android:textSize="17sp"
                    android:textStyle="bold" />

                <LinearLayout
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="12dp"
                    android:layout_weight="1"
                    android:orientation="vertical">

                    <TextView
                        android:id="@+id/greetingText"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Good Evening"
                        android:textColor="#CBD5E1"
                        android:textSize="13sp" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Playlist"
                        android:textColor="#FFFFFF"
                        android:textSize="21sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <ImageButton
                    android:id="@+id/homeDspBtn"
                    android:layout_width="40dp"
                    android:layout_height="40dp"
                    android:background="?attr/selectableItemBackgroundBorderless"
                    android:contentDescription="DSP"
                    android:src="@drawable/ic_eq_wave" />

                <ImageButton
                    android:id="@+id/homeSettingsBtn"
                    android:layout_width="40dp"
                    android:layout_height="40dp"
                    android:layout_marginStart="4dp"
                    android:background="?attr/selectableItemBackgroundBorderless"
                    android:contentDescription="Settings"
                    android:src="@drawable/ic_settings" />
            </LinearLayout>

            <!-- Filter Pills -->
            <HorizontalScrollView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="14dp"
                android:scrollbars="none">

                <LinearLayout
                    android:id="@+id/homePillsContainer"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:orientation="horizontal" />
            </HorizontalScrollView>

            <ScrollView
                android:layout_width="match_parent"
                android:layout_height="0dp"
                android:layout_marginTop="12dp"
                android:layout_weight="1"
                android:scrollbars="none">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical">

                    <!-- 2-Column Quick Mix Grid -->
                    <LinearLayout
                        android:id="@+id/homeQuickGrid"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="vertical" />

                    <!-- Section Header -->
                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="18dp"
                        android:layout_marginBottom="10dp"
                        android:gravity="center_vertical"
                        android:orientation="horizontal">

                        <TextView
                            android:id="@+id/homeSectionTitle"
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_weight="1"
                            android:text="Recently Added"
                            android:textColor="#FFFFFF"
                            android:textSize="19sp"
                            android:textStyle="bold" />

                        <com.google.android.material.button.MaterialButton
                            android:id="@+id/homeShuffleAllBtn"
                            style="@style/Widget.Material3.Button.TonalButton"
                            android:layout_width="wrap_content"
                            android:layout_height="32dp"
                            android:insetTop="0dp"
                            android:insetBottom="0dp"
                            android:minWidth="0dp"
                            android:paddingHorizontal="12dp"
                            android:text="Shuffle"
                            android:textColor="#FFFFFF"
                            android:textSize="11sp"
                            app:backgroundTint="#181C38"
                            app:cornerRadius="16dp" />
                    </LinearLayout>

                    <TextView
                        android:id="@+id/homeEmptyText"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="24dp"
                        android:gravity="center"
                        android:text="Koi media nahi mili.\nStorage permission allow karein ya Settings se '+ File' kholein."
                        android:textColor="#8E92B2"
                        android:textSize="14sp"
                        android:visibility="gone" />

                    <LinearLayout
                        android:id="@+id/homeListContainer"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="vertical" />
                </LinearLayout>
            </ScrollView>
        </LinearLayout>

        <!-- TAB 2: SEARCH -->
        <LinearLayout
            android:id="@+id/tabSearch"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:orientation="vertical"
            android:paddingHorizontal="16dp"
            android:paddingTop="14dp"
            android:visibility="gone">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="Search"
                    android:textColor="#FFFFFF"
                    android:textSize="24sp"
                    android:textStyle="bold" />

                <ImageButton
                    android:id="@+id/searchSettingsBtn"
                    android:layout_width="40dp"
                    android:layout_height="40dp"
                    android:background="?attr/selectableItemBackgroundBorderless"
                    android:contentDescription="Settings"
                    android:src="@drawable/ic_settings" />
            </LinearLayout>

            <EditText
                android:id="@+id/globalSearchInput"
                android:layout_width="match_parent"
                android:layout_height="46dp"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_search_pill"
                android:drawableStart="@drawable/ic_search"
                android:drawablePadding="10dp"
                android:hint="Songs, Movies, Artists, Folders..."
                android:paddingHorizontal="14dp"
                android:singleLine="true"
                android:textColor="#FFFFFF"
                android:textColorHint="#8E92B2"
                android:textSize="14sp" />

            <TextView
                android:id="@+id/searchCountText"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="10dp"
                android:text="All Media"
                android:textColor="#8E92B2"
                android:textSize="12sp" />

            <ScrollView
                android:layout_width="match_parent"
                android:layout_height="0dp"
                android:layout_marginTop="8dp"
                android:layout_weight="1"
                android:scrollbars="none">

                <LinearLayout
                    android:id="@+id/searchResultsContainer"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical" />
            </ScrollView>
        </LinearLayout>

        <!-- TAB 3: MY LIBRARY (GAANA STYLE) -->
        <LinearLayout
            android:id="@+id/tabLibrary"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:orientation="vertical"
            android:paddingHorizontal="16dp"
            android:paddingTop="14dp"
            android:visibility="gone">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="My Library"
                    android:textColor="#FFFFFF"
                    android:textSize="24sp"
                    android:textStyle="bold" />

                <ImageButton
                    android:id="@+id/librarySettingsBtn"
                    android:layout_width="40dp"
                    android:layout_height="40dp"
                    android:background="?attr/selectableItemBackgroundBorderless"
                    android:contentDescription="Settings"
                    android:src="@drawable/ic_settings" />
            </LinearLayout>

            <HorizontalScrollView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:scrollbars="none">

                <LinearLayout
                    android:id="@+id/libraryPillsContainer"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:orientation="horizontal" />
            </HorizontalScrollView>

            <EditText
                android:id="@+id/librarySearchInput"
                android:layout_width="match_parent"
                android:layout_height="44dp"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_search_pill"
                android:drawableStart="@drawable/ic_search"
                android:drawablePadding="10dp"
                android:hint="Find in library"
                android:paddingHorizontal="14dp"
                android:singleLine="true"
                android:textColor="#FFFFFF"
                android:textColorHint="#8E92B2"
                android:textSize="14sp" />

            <ScrollView
                android:layout_width="match_parent"
                android:layout_height="0dp"
                android:layout_marginTop="12dp"
                android:layout_weight="1"
                android:scrollbars="none">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical">

                    <!-- Quick Library Summary Rows (Liked / Songs / Videos) -->
                    <LinearLayout
                        android:id="@+id/libraryQuickRows"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="vertical" />

                    <TextView
                        android:id="@+id/libraryListHeader"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="14dp"
                        android:layout_marginBottom="8dp"
                        android:text="Recent Activity"
                        android:textColor="#CBD5E1"
                        android:textSize="14sp"
                        android:textStyle="bold" />

                    <LinearLayout
                        android:id="@+id/libraryListContainer"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="vertical" />
                </LinearLayout>
            </ScrollView>
        </LinearLayout>
    </FrameLayout>

    <!-- GAANA-STYLE MAGENTA FLOATING MINI-PLAYER -->
    <LinearLayout
        android:id="@+id/miniPlayerCard"
        android:layout_width="match_parent"
        android:layout_height="60dp"
        android:layout_marginHorizontal="10dp"
        android:layout_marginBottom="6dp"
        android:background="@drawable/bg_mini_player"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingHorizontal="10dp"
        android:visibility="gone">

        <com.google.android.material.card.MaterialCardView
            android:layout_width="42dp"
            android:layout_height="42dp"
            app:cardBackgroundColor="#261324"
            app:cardCornerRadius="8dp"
            app:cardElevation="0dp">

            <ImageView
                android:layout_width="match_parent"
                android:layout_height="match_parent"
                android:padding="9dp"
                android:src="@drawable/ic_music_note_art" />
        </com.google.android.material.card.MaterialCardView>

        <LinearLayout
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="10dp"
            android:layout_weight="1"
            android:orientation="vertical">

            <TextView
                android:id="@+id/miniPlayerTitle"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:ellipsize="end"
                android:maxLines="1"
                android:text="Now Playing"
                android:textColor="#FFFFFF"
                android:textSize="14sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/miniPlayerSub"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:ellipsize="end"
                android:maxLines="1"
                android:text="UltraPlayer Pro"
                android:textColor="#FBCFE8"
                android:textSize="11sp" />
        </LinearLayout>

        <ImageButton
            android:id="@+id/miniLikeBtn"
            android:layout_width="38dp"
            android:layout_height="38dp"
            android:background="?attr/selectableItemBackgroundBorderless"
            android:contentDescription="Like"
            android:src="@drawable/ic_heart_outline" />

        <ImageButton
            android:id="@+id/miniPlayPauseBtn"
            android:layout_width="40dp"
            android:layout_height="40dp"
            android:background="?attr/selectableItemBackgroundBorderless"
            android:contentDescription="Play Pause"
            android:src="@drawable/ic_pause_white" />

        <ImageButton
            android:id="@+id/miniNextBtn"
            android:layout_width="38dp"
            android:layout_height="38dp"
            android:background="?attr/selectableItemBackgroundBorderless"
            android:contentDescription="Next"
            android:src="@drawable/ic_skip_next" />
    </LinearLayout>

    <!-- 3-TAB BOTTOM NAVIGATION (HOME / SEARCH / MY LIBRARY) -->
    <com.google.android.material.bottomnavigation.BottomNavigationView
        android:id="@+id/bottomNav"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="#07091A"
        app:itemActiveIndicatorStyle="@null"
        app:itemIconTint="@color/nav_item_color"
        app:itemTextColor="@color/nav_item_color"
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

    <!-- Video Playback Surface -->
    <androidx.media3.ui.PlayerView
        android:id="@+id/playerView"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        app:show_buffering="when_playing"
        app:show_subtitle_button="true"
        app:use_controller="true" />

    <!-- GAANA-STYLE NOW PLAYING MUSIC UI -->
    <LinearLayout
        android:id="@+id/audioOverlay"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:background="@drawable/bg_now_playing"
        android:clickable="true"
        android:focusable="true"
        android:orientation="vertical"
        android:paddingHorizontal="22dp"
        android:paddingTop="38dp"
        android:paddingBottom="18dp"
        android:visibility="gone">

        <!-- Top Music Header -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageButton
                android:id="@+id/musicBackBtn"
                android:layout_width="42dp"
                android:layout_height="42dp"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:contentDescription="Back"
                android:src="@drawable/ic_arrow_down" />

            <View
                android:layout_width="0dp"
                android:layout_height="1dp"
                android:layout_weight="1" />

            <ImageButton
                android:id="@+id/musicDspBtn"
                android:layout_width="42dp"
                android:layout_height="42dp"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:contentDescription="Studio DSP"
                android:src="@drawable/ic_eq_wave" />

            <ImageButton
                android:id="@+id/musicMoreBtn"
                android:layout_width="42dp"
                android:layout_height="42dp"
                android:layout_marginStart="6dp"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:contentDescription="Options"
                android:src="@drawable/ic_more_vert" />
        </LinearLayout>

        <!-- Large Square Rounded Album Art -->
        <FrameLayout
            android:layout_width="match_parent"
            android:layout_height="0dp"
            android:layout_weight="1"
            android:paddingVertical="16dp">

            <com.google.android.material.card.MaterialCardView
                android:layout_width="290dp"
                android:layout_height="290dp"
                android:layout_gravity="center"
                app:cardBackgroundColor="#1A1216"
                app:cardCornerRadius="16dp"
                app:cardElevation="14dp">

                <ImageView
                    android:id="@+id/albumArtImage"
                    android:layout_width="match_parent"
                    android:layout_height="match_parent"
                    android:background="@drawable/bg_album_placeholder"
                    android:padding="76dp"
                    android:scaleType="centerInside"
                    android:src="@drawable/ic_music_note_art" />
            </com.google.android.material.card.MaterialCardView>
        </FrameLayout>

        <!-- Title + Artist + Heart Row -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:orientation="vertical">

                <TextView
                    android:id="@+id/audioOverlayTitle"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:ellipsize="end"
                    android:maxLines="1"
                    android:text="Song Title"
                    android:textColor="#FFFFFF"
                    android:textSize="21sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/audioOverlayMeta"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp"
                    android:ellipsize="end"
                    android:maxLines="1"
                    android:text="Hi-Res Studio Audio"
                    android:textColor="#CBD5E1"
                    android:textSize="13sp" />
            </LinearLayout>

            <ImageButton
                android:id="@+id/musicLikeBtn"
                android:layout_width="44dp"
                android:layout_height="44dp"
                android:layout_marginStart="8dp"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:contentDescription="Like"
                android:src="@drawable/ic_heart_outline" />
        </LinearLayout>

        <!-- Clean White SeekBar -->
        <SeekBar
            android:id="@+id/musicSeekBar"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="20dp"
            android:paddingStart="2dp"
            android:paddingEnd="2dp"
            android:progressBackgroundTint="#4DFFFFFF"
            android:progressTint="#FFFFFF"
            android:thumbTint="#FFFFFF" />

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal">

            <TextView
                android:id="@+id/musicCurrentTime"
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:text="0:00"
                android:textColor="#CBD5E1"
                android:textSize="12sp" />

            <TextView
                android:id="@+id/musicTotalTime"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="0:00"
                android:textColor="#CBD5E1"
                android:textSize="12sp" />
        </LinearLayout>

        <!-- Transport Controls (White Circle Play/Pause) -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="16dp"
            android:gravity="center"
            android:orientation="horizontal">

            <ImageButton
                android:id="@+id/musicShuffleBtn"
                android:layout_width="42dp"
                android:layout_height="42dp"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:contentDescription="Shuffle"
                android:src="@drawable/ic_shuffle" />

            <View
                android:layout_width="0dp"
                android:layout_height="1dp"
                android:layout_weight="1" />

            <ImageButton
                android:id="@+id/musicPrevBtn"
                android:layout_width="48dp"
                android:layout_height="48dp"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:contentDescription="Previous"
                android:src="@drawable/ic_skip_prev" />

            <View
                android:layout_width="0dp"
                android:layout_height="1dp"
                android:layout_weight="1" />

            <ImageButton
                android:id="@+id/musicPlayPauseBtn"
                android:layout_width="68dp"
                android:layout_height="68dp"
                android:background="@drawable/bg_white_circle"
                android:contentDescription="Play Pause"
                android:elevation="6dp"
                android:src="@drawable/ic_pause_dark" />

            <View
                android:layout_width="0dp"
                android:layout_height="1dp"
                android:layout_weight="1" />

            <ImageButton
                android:id="@+id/musicNextBtn"
                android:layout_width="48dp"
                android:layout_height="48dp"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:contentDescription="Next"
                android:src="@drawable/ic_skip_next" />

            <View
                android:layout_width="0dp"
                android:layout_height="1dp"
                android:layout_weight="1" />

            <ImageButton
                android:id="@+id/musicRepeatBtn"
                android:layout_width="42dp"
                android:layout_height="42dp"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:contentDescription="Repeat"
                android:src="@drawable/ic_repeat" />
        </LinearLayout>

        <!-- Minimal Bottom Bar (DSP / Queue / Sleep) -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="24dp"
            android:gravity="center"
            android:orientation="horizontal">

            <TextView
                android:id="@+id/musicBottomDsp"
                android:layout_width="0dp"
                android:layout_height="36dp"
                android:layout_weight="1"
                android:gravity="center"
                android:text="Studio DSP"
                android:textColor="#CBD5E1"
                android:textSize="14sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/musicBottomQueue"
                android:layout_width="0dp"
                android:layout_height="36dp"
                android:layout_weight="1"
                android:gravity="center"
                android:text="Queue"
                android:textColor="#FFFFFF"
                android:textSize="14sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/musicBottomSleep"
                android:layout_width="0dp"
                android:layout_height="36dp"
                android:layout_weight="1"
                android:gravity="center"
                android:text="Sleep"
                android:textColor="#CBD5E1"
                android:textSize="14sp"
                android:textStyle="bold" />
        </LinearLayout>
    </LinearLayout>

    <!-- AMOLED Night Dimmer -->
    <View
        android:id="@+id/nightDimOverlay"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:background="#00000000"
        android:clickable="false"
        android:focusable="false" />

    <!-- Video Mode Top Bar -->
    <LinearLayout
        android:id="@+id/topBar"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="top"
        android:background="#B307091A"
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
            android:textColor="#FFFFFF" />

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
                android:text="32-bit Float Hi-Res Engine"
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

    <!-- Invisible Gesture HUD -->
    <TextView
        android:id="@+id/gestureHud"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_gravity="center"
        android:background="#CC07091A"
        android:paddingHorizontal="22dp"
        android:paddingVertical="12dp"
        android:textColor="#FFFFFF"
        android:textSize="17sp"
        android:textStyle="bold"
        android:visibility="gone" />

    <!-- Screen Lock Unlock Button -->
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

    <!-- Video Mode Bottom Controls -->
    <HorizontalScrollView
        android:id="@+id/bottomControls"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="bottom"
        android:background="#B307091A"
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
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                android:textStyle="bold"
                app:backgroundTint="#E72C30"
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
                app:backgroundTint="#1C1E38"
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
                app:backgroundTint="#1C1E38"
                app:cornerRadius="10dp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/audioModeBtn"
                android:layout_width="wrap_content"
                android:layout_height="38dp"
                android:layout_marginEnd="6dp"
                android:insetTop="0dp"
                android:insetBottom="0dp"
                android:text="Music UI"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                app:backgroundTint="#1C1E38"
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
                app:backgroundTint="#1C1E38"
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
                app:backgroundTint="#1C1E38"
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
                app:backgroundTint="#1C1E38"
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
                app:backgroundTint="#1C1E38"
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
                app:backgroundTint="#1C1E38"
                app:cornerRadius="10dp" />
        </LinearLayout>
    </HorizontalScrollView>
</FrameLayout>
EOF

cat << 'EOF' > app/src/main/java/com/myapps/ultraplayer/LikedStore.kt
package com.myapps.ultraplayer

import android.content.Context

object LikedStore {
    private const val PREFS = "ultraplayer_likes"
    private const val KEY = "liked_uris"

    fun getAll(context: Context): Set<String> {
        return context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getStringSet(KEY, emptySet()) ?: emptySet()
    }

    fun isLiked(context: Context, uri: String?): Boolean {
        if (uri.isNullOrEmpty()) return false
        return getAll(context).contains(uri)
    }

    fun toggle(context: Context, uri: String?): Boolean {
        if (uri.isNullOrEmpty()) return false
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val set = HashSet(getAll(context))
        val added = if (set.contains(uri)) {
            set.remove(uri)
            false
        } else {
            set.add(uri)
            true
        }
        prefs.edit().putStringSet(KEY, set).apply()
        return added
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
        if (mode != SoundMode.CUSTOM) loadPresetValues(mode)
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
            SoundMode.CINEMA_3D -> { surroundPercent = 60; bassPercent = 35; dialogueBoostEnabled = true; limiterEnabled = true; cinemaHallReverb = false }
            SoundMode.STUDIO_REF -> { surroundPercent = 0; bassPercent = 0; volumeBoostDb = 0; dialogueBoostEnabled = false; limiterEnabled = true; cinemaHallReverb = false }
            SoundMode.NIGHT_THEATER -> { surroundPercent = 25; bassPercent = 10; dialogueBoostEnabled = true; limiterEnabled = true; cinemaHallReverb = false }
            SoundMode.DEEP_BASS -> { surroundPercent = 40; bassPercent = 75; dialogueBoostEnabled = false; limiterEnabled = true; cinemaHallReverb = false }
            SoundMode.VOCAL_DOC -> { surroundPercent = 0; bassPercent = 0; dialogueBoostEnabled = true; limiterEnabled = true; cinemaHallReverb = false }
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
                    2, true, 10, true, 3, false, 0, true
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
                mbc.setBand(0, DynamicsProcessing.MbcBand(true, 250f, 10f, 120f, if (isNight) 4.0f else 1.8f, if (isNight) -24f else -16f, 6f, -90f, 1.0f, 0f, if (isNight) -1.5f else 0.5f))
                mbc.setBand(1, DynamicsProcessing.MbcBand(true, 4000f, 5f, 80f, if (isNight) 3.5f else 2.2f, if (isNight) -26f else -20f, 6f, -90f, 1.0f, 0f, if (dialogueBoostEnabled) 2.5f else 0f))
                mbc.setBand(2, DynamicsProcessing.MbcBand(true, 20000f, 5f, 70f, if (isNight) 3.0f else 1.6f, -18f, 6f, -90f, 1.0f, 0f, if (isNight) 0f else 1.0f))
                dp.setMbcAllChannelsTo(mbc)

                val limiter = DynamicsProcessing.Limiter(true, isEnabled && limiterEnabled, 0, 1.0f, 60.0f, 10.0f, -0.5f, 0.0f)
                dp.setLimiterAllChannelsTo(limiter)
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
        if (currentSessionId == 0) {
            Toast.makeText(context, "Settings save hongi aur media play karte hi apply ho jayengi.", Toast.LENGTH_SHORT).show()
        }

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

        val dialogueSwitch = SwitchMaterial(context).apply { text = "Cinema Dialogue Clarity"; setTextColor(Color.parseColor("#E2E8F0")); isChecked = dialogueBoostEnabled; setOnCheckedChangeListener { _, c -> dialogueBoostEnabled = c; applyAll() } }
        val limiterSwitch = SwitchMaterial(context).apply { text = "Anti-Clipping Limiter"; setTextColor(Color.parseColor("#E2E8F0")); isChecked = limiterEnabled; setOnCheckedChangeListener { _, c -> limiterEnabled = c; applyAll() } }
        val hallSwitch = SwitchMaterial(context).apply { text = "Cinema Hall Depth"; setTextColor(Color.parseColor("#E2E8F0")); isChecked = cinemaHallReverb; setOnCheckedChangeListener { _, c -> cinemaHallReverb = c; applyAll() } }
        root.addView(dialogueSwitch); root.addView(limiterSwitch); root.addView(hallSwitch)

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
                    dialogueSwitch.isChecked = dialogueBoostEnabled; limiterSwitch.isChecked = limiterEnabled; hallSwitch.isChecked = cinemaHallReverb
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
            if (minutes <= 0) { sleepEndTimeMs = 0L; return }
            val delayMs = minutes * 60_000L
            sleepEndTimeMs = System.currentTimeMillis() + delayMs
            timerHandler.postDelayed(sleepRunnable, delayMs)
        }

        fun getRemainingSleepMs(): Long {
            val rem = sleepEndTimeMs - System.currentTimeMillis()
            if (rem <= 0L) { sleepEndTimeMs = 0L; return 0L }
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
            .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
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
                if (sid != C.AUDIO_SESSION_ID_UNSET) StudioAudioEngine.attachToSession(sid)
            }
            override fun onIsPlayingChanged(isPlaying: Boolean) {
                val sid = player.audioSessionId
                if (isPlaying && sid != C.AUDIO_SESSION_ID_UNSET) StudioAudioEngine.attachToSession(sid)
            }
        })

        val openPlayerIntent = Intent(this, PlayerActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, openPlayerIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        mediaSession = MediaSession.Builder(this, player)
            .setSessionActivity(pendingIntent)
            .build()
    }

    override fun onGetSession(controllerInfo: MediaSession.ControllerInfo): MediaSession? = mediaSession

    override fun onTaskRemoved(rootIntent: Intent?) {
        val player = mediaSession?.player
        if (player == null || !player.playWhenReady || player.mediaItemCount == 0) stopSelf()
    }

    override fun onDestroy() {
        timerHandler.removeCallbacks(sleepRunnable)
        sleepEndTimeMs = 0L
        StudioAudioEngine.release()
        activePlayer = null
        mediaSession?.run { player.release(); release(); mediaSession = null }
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
import android.graphics.BitmapFactory
import android.graphics.Color
import android.media.AudioManager
import android.media.MediaMetadataRetriever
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
import android.widget.ImageButton
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.SeekBar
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
import java.util.concurrent.Executors
import kotlin.math.abs

@OptIn(UnstableApi::class)
class PlayerActivity : AppCompatActivity() {

    private lateinit var playerView: PlayerView
    private lateinit var topBar: LinearLayout
    private lateinit var bottomControls: View
    private lateinit var audioOverlay: LinearLayout
    private lateinit var audioOverlayTitle: TextView
    private lateinit var audioOverlayMeta: TextView
    private lateinit var albumArtImage: ImageView
    private lateinit var musicLikeBtn: ImageButton
    private lateinit var musicSeekBar: SeekBar
    private lateinit var musicCurrentTime: TextView
    private lateinit var musicTotalTime: TextView
    private lateinit var musicShuffleBtn: ImageButton
    private lateinit var musicPrevBtn: ImageButton
    private lateinit var musicPlayPauseBtn: ImageButton
    private lateinit var musicNextBtn: ImageButton
    private lateinit var musicRepeatBtn: ImageButton
    private lateinit var musicBottomSleep: TextView

    private lateinit var nightDimOverlay: View
    private lateinit var playerTitle: TextView
    private lateinit var codecBadge: TextView
    private lateinit var sleepBadge: TextView
    private lateinit var gestureHud: TextView
    private lateinit var unlockScreenBtn: MaterialButton

    private lateinit var dspBtn: MaterialButton
    private lateinit var nightDimBtn: MaterialButton
    private lateinit var audioModeBtn: MaterialButton
    private lateinit var speedBtn: MaterialButton
    private lateinit var resizeBtn: MaterialButton

    private var controllerFuture: ListenableFuture<MediaController>? = null
    private var mediaController: MediaController? = null
    private val artExecutor = Executors.newSingleThreadExecutor()

    private var queueUris: List<Uri> = emptyList()
    private var queueTitles: List<String> = emptyList()
    private var startIndex: Int = 0
    private var shouldLoadQueue = false

    private var backgroundPlayEnabled = true
    private var audioOnlyMode = false
    private var currentMediaHasVideo = true
    private var isMusicUiVisible = false
    private var isUserSeekingMusic = false
    private var currentArtist = ""
    private var currentAudioCodecText = "Hi-Res Studio Audio"

    private var isScreenLocked = false
    private var nightDimLevel = 0
    private var subScale = 1.0f
    private var subColor = Color.WHITE
    private val speeds = floatArrayOf(0.5f, 0.75f, 1.0f, 1.25f, 1.5f, 2.0f)
    private var speedIndex = 2
    private var resizeIndex = 0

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
                val label = String.format("%02d:%02d", (remMs / 60_000L).toInt(), ((remMs % 60_000L) / 1000L).toInt())
                sleepBadge.text = "Sleep $label"
                sleepBadge.visibility = View.VISIBLE
                musicBottomSleep.text = "Sleep $label"
            } else {
                sleepBadge.visibility = View.GONE
                musicBottomSleep.text = "Sleep"
            }

            val ctrl = mediaController
            if (ctrl != null && isMusicUiVisible && !isUserSeekingMusic) {
                val dur = ctrl.duration.coerceAtLeast(0L)
                val pos = ctrl.currentPosition.coerceAtLeast(0L)
                if (dur > 0L) {
                    musicSeekBar.max = dur.toInt()
                    musicSeekBar.progress = pos.toInt().coerceIn(0, dur.toInt())
                    musicCurrentTime.text = formatMs(pos)
                    musicTotalTime.text = formatMs(dur)
                }
            }
            uiHandler.postDelayed(this, 350L)
        }
    }

    private val pickSubtitleLauncher = registerForActivityResult(
        ActivityResultContracts.OpenDocument()
    ) { subUri: Uri? -> if (subUri != null) attachExternalSubtitle(subUri) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableCurvedEdgeFullscreen()
        setContentView(R.layout.activity_player)

        edgeMarginPx = 36f * resources.displayMetrics.density
        backgroundPlayEnabled = getSharedPreferences("ultraplayer_prefs", Context.MODE_PRIVATE)
            .getBoolean("bg_play_default", true)

        bindViews()
        parseIncomingIntent(intent)
        setupButtons()
        setupMusicControls()
        setupInvisibleGestures()
        dspBtn.text = StudioAudioEngine.currentMode.label
        applySubtitleStyle()
    }

    private fun enableCurvedEdgeFullscreen() {
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        WindowCompat.setDecorFitsSystemWindows(window, false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }
        hideSystemBars()
    }

    private fun hideSystemBars() {
        val controller = WindowInsetsControllerCompat(window, window.decorView)
        controller.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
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
        albumArtImage = findViewById(R.id.albumArtImage)
        musicLikeBtn = findViewById(R.id.musicLikeBtn)
        musicSeekBar = findViewById(R.id.musicSeekBar)
        musicCurrentTime = findViewById(R.id.musicCurrentTime)
        musicTotalTime = findViewById(R.id.musicTotalTime)
        musicShuffleBtn = findViewById(R.id.musicShuffleBtn)
        musicPrevBtn = findViewById(R.id.musicPrevBtn)
        musicPlayPauseBtn = findViewById(R.id.musicPlayPauseBtn)
        musicNextBtn = findViewById(R.id.musicNextBtn)
        musicRepeatBtn = findViewById(R.id.musicRepeatBtn)
        musicBottomSleep = findViewById(R.id.musicBottomSleep)

        nightDimOverlay = findViewById(R.id.nightDimOverlay)
        playerTitle = findViewById(R.id.playerTitle)
        codecBadge = findViewById(R.id.codecBadge)
        sleepBadge = findViewById(R.id.sleepBadge)
        gestureHud = findViewById(R.id.gestureHud)
        unlockScreenBtn = findViewById(R.id.unlockScreenBtn)

        dspBtn = findViewById(R.id.dspBtn)
        nightDimBtn = findViewById(R.id.nightDimBtn)
        audioModeBtn = findViewById(R.id.audioModeBtn)
        speedBtn = findViewById(R.id.speedBtn)
        resizeBtn = findViewById(R.id.resizeBtn)

        playerView.setControllerVisibilityListener(PlayerView.ControllerVisibilityListener { vis ->
            if (!isScreenLocked && !isMusicUiVisible) {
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
        if (shouldLoadQueue && mediaController != null) loadQueueIntoController(mediaController!!)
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
            applyInitialTrackHint(queueUris[startIndex], queueTitles.getOrElse(startIndex) { "Media" })
            return
        }

        val singleUri = intent.getStringExtra("MEDIA_URI")?.let { Uri.parse(it) }
            ?: if (intent.action == Intent.ACTION_VIEW) intent.data else null

        if (singleUri != null) {
            val title = intent.getStringExtra("MEDIA_TITLE") ?: singleUri.lastPathSegment ?: "Media Playback"
            queueUris = listOf(singleUri)
            queueTitles = listOf(title)
            startIndex = 0
            shouldLoadQueue = true
            applyInitialTrackHint(singleUri, title)
        }
    }

    private fun applyInitialTrackHint(uri: Uri, rawTitle: String) {
        val clean = cleanTrackName(rawTitle)
        playerTitle.text = rawTitle
        audioOverlayTitle.text = clean
        updateLikeIcon(uri.toString())
        if (isAudioFileHint(uri, rawTitle)) {
            currentMediaHasVideo = false
            setMusicUiVisible(true)
        } else {
            currentMediaHasVideo = true
            if (!audioOnlyMode) setMusicUiVisible(false)
        }
        loadArtworkAndMetadata(uri, clean)
    }

    private fun isAudioFileHint(uri: Uri, title: String): Boolean {
        val lower = "${title.lowercase()} ${uri.toString().lowercase()}"
        val audioExts = listOf(".mp3", ".flac", ".wav", ".m4a", ".aac", ".ogg", ".opus", ".alac", ".ape", ".wma")
        return audioExts.any { lower.contains(it) } || uri.toString().contains("/audio/")
    }

    private fun cleanTrackName(name: String): String {
        return name.replace(Regex("\\.(mp3|flac|wav|m4a|aac|ogg|opus|alac|mp4|mkv|webm)$", RegexOption.IGNORE_CASE), "").trim()
    }

    private fun setMusicUiVisible(show: Boolean) {
        isMusicUiVisible = show
        audioOverlay.visibility = if (show) View.VISIBLE else View.GONE
        if (show) {
            topBar.visibility = View.GONE
            bottomControls.visibility = View.GONE
            playerView.hideController()
        } else if (!isScreenLocked) {
            topBar.visibility = View.VISIBLE
            bottomControls.visibility = View.VISIBLE
        }
    }

    private fun updateLikeIcon(uriStr: String?) {
        val liked = LikedStore.isLiked(this, uriStr)
        musicLikeBtn.setImageResource(if (liked) R.drawable.ic_heart_filled else R.drawable.ic_heart_outline)
    }

    private fun loadArtworkAndMetadata(uri: Uri?, fallbackTitle: String) {
        currentArtist = ""
        resetPlaceholderArt()
        if (uri == null) return

        artExecutor.execute {
            var bmp: android.graphics.Bitmap? = null
            var metaTitle: String? = null
            var metaArtist: String? = null
            val retriever = MediaMetadataRetriever()
            try {
                retriever.setDataSource(this, uri)
                metaTitle = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_TITLE)
                metaArtist = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_ARTIST)
                val pic = retriever.embeddedPicture
                if (pic != null && pic.isNotEmpty()) {
                    val opts = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                    BitmapFactory.decodeByteArray(pic, 0, pic.size, opts)
                    var sample = 1
                    while (opts.outWidth / sample > 800 || opts.outHeight / sample > 800) sample *= 2
                    bmp = BitmapFactory.decodeByteArray(pic, 0, pic.size, BitmapFactory.Options().apply { inSampleSize = sample })
                }
            } catch (_: Exception) {
            } finally {
                try { retriever.release() } catch (_: Exception) {}
            }

            runOnUiThread {
                if (isFinishing || isDestroyed) return@runOnUiThread
                audioOverlayTitle.text = if (!metaTitle.isNullOrBlank()) metaTitle else fallbackTitle
                currentArtist = metaArtist?.takeIf { it.isNotBlank() && it != "<unknown>" } ?: ""
                refreshMusicMetaLine()
                if (bmp != null) {
                    albumArtImage.setPadding(0, 0, 0, 0)
                    albumArtImage.scaleType = ImageView.ScaleType.CENTER_CROP
                    albumArtImage.setImageBitmap(bmp)
                } else {
                    resetPlaceholderArt()
                }
            }
        }
    }

    private fun resetPlaceholderArt() {
        val pad = (76 * resources.displayMetrics.density).toInt()
        albumArtImage.setPadding(pad, pad, pad, pad)
        albumArtImage.scaleType = ImageView.ScaleType.CENTER_INSIDE
        albumArtImage.setImageResource(R.drawable.ic_music_note_art)
    }

    private fun refreshMusicMetaLine() {
        val parts = mutableListOf<String>()
        if (currentArtist.isNotEmpty()) parts.add(currentArtist)
        parts.add(currentAudioCodecText)
        parts.add(StudioAudioEngine.currentMode.label)
        audioOverlayMeta.text = parts.joinToString("  •  ")
    }

    private fun setupMusicControls() {
        findViewById<ImageButton>(R.id.musicBackBtn).setOnClickListener { finish() }

        val openDsp = {
            StudioAudioEngine.showMasteringConsole(this) {
                dspBtn.text = StudioAudioEngine.currentMode.label
                refreshMusicMetaLine()
            }
        }
        findViewById<ImageButton>(R.id.musicDspBtn).setOnClickListener { openDsp() }
        findViewById<TextView>(R.id.musicBottomDsp).setOnClickListener { openDsp() }
        findViewById<TextView>(R.id.musicBottomQueue).setOnClickListener { showUpNextQueueDialog() }
        musicBottomSleep.setOnClickListener { showSleepTimerDialog() }

        findViewById<ImageButton>(R.id.musicMoreBtn).setOnClickListener {
            val items = mutableListOf(
                "Studio & Theater DSP (${StudioAudioEngine.currentMode.label})",
                "Playback Speed (${speeds[speedIndex]}x)",
                "Sleep Timer",
                "Skip Silence (${if (PlaybackService.skipSilence) "ON" else "OFF"})"
            )
            if (currentMediaHasVideo) items.add("Switch to Video Mode")
            AlertDialog.Builder(this)
                .setTitle("Player Options")
                .setItems(items.toTypedArray()) { _, which ->
                    when (which) {
                        0 -> openDsp()
                        1 -> {
                            speedIndex = (speedIndex + 1) % speeds.size
                            val s = speeds[speedIndex]
                            mediaController?.setPlaybackSpeed(s)
                            speedBtn.text = "${s}x"
                            showHud("Speed: ${s}x")
                        }
                        2 -> showSleepTimerDialog()
                        3 -> {
                            val next = !PlaybackService.skipSilence
                            PlaybackService.setSkipSilenceEnabled(next)
                            showHud(if (next) "Skip Silence ON" else "Skip Silence OFF")
                        }
                        4 -> {
                            audioOnlyMode = false
                            setMusicUiVisible(false)
                        }
                    }
                }.show()
        }

        musicLikeBtn.setOnClickListener {
            val uriStr = mediaController?.currentMediaItem?.localConfiguration?.uri?.toString()
            val liked = LikedStore.toggle(this, uriStr)
            updateLikeIcon(uriStr)
            showHud(if (liked) "Added to Liked Songs" else "Removed from Liked")
        }

        musicSeekBar.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
            override fun onProgressChanged(sb: SeekBar?, progress: Int, fromUser: Boolean) {
                if (fromUser) musicCurrentTime.text = formatMs(progress.toLong())
            }
            override fun onStartTrackingTouch(sb: SeekBar?) { isUserSeekingMusic = true }
            override fun onStopTrackingTouch(sb: SeekBar?) {
                isUserSeekingMusic = false
                if (sb != null) mediaController?.seekTo(sb.progress.toLong())
            }
        })

        musicPlayPauseBtn.setOnClickListener {
            val ctrl = mediaController ?: return@setOnClickListener
            if (ctrl.isPlaying) ctrl.pause() else ctrl.play()
        }

        musicPrevBtn.setOnClickListener {
            val ctrl = mediaController ?: return@setOnClickListener
            if (ctrl.currentPosition > 3500L) ctrl.seekTo(0L)
            else if (ctrl.hasPreviousMediaItem()) ctrl.seekToPreviousMediaItem()
            else ctrl.seekTo(0L)
        }

        musicNextBtn.setOnClickListener {
            val ctrl = mediaController ?: return@setOnClickListener
            if (ctrl.hasNextMediaItem()) ctrl.seekToNextMediaItem() else showHud("Last Track")
        }

        musicShuffleBtn.setOnClickListener {
            val ctrl = mediaController ?: return@setOnClickListener
            val next = !ctrl.shuffleModeEnabled
            ctrl.shuffleModeEnabled = next
            syncMusicTransportState(ctrl)
            showHud(if (next) "Shuffle ON" else "Shuffle OFF")
        }

        musicRepeatBtn.setOnClickListener {
            val ctrl = mediaController ?: return@setOnClickListener
            val nextMode = when (ctrl.repeatMode) {
                Player.REPEAT_MODE_OFF -> Player.REPEAT_MODE_ALL
                Player.REPEAT_MODE_ALL -> Player.REPEAT_MODE_ONE
                else -> Player.REPEAT_MODE_OFF
            }
            ctrl.repeatMode = nextMode
            syncMusicTransportState(ctrl)
            showHud(when (nextMode) {
                Player.REPEAT_MODE_ALL -> "Repeat All"
                Player.REPEAT_MODE_ONE -> "Repeat One"
                else -> "Repeat OFF"
            })
        }
    }

    private fun syncMusicTransportState(ctrl: MediaController) {
        musicPlayPauseBtn.setImageResource(if (ctrl.isPlaying) R.drawable.ic_pause_dark else R.drawable.ic_play_dark)
        musicShuffleBtn.setColorFilter(if (ctrl.shuffleModeEnabled) Color.parseColor("#E72C30") else Color.parseColor("#CBD5E1"))
        val repColor = when (ctrl.repeatMode) {
            Player.REPEAT_MODE_ONE -> Color.parseColor("#38BDF8")
            Player.REPEAT_MODE_ALL -> Color.parseColor("#E72C30")
            else -> Color.parseColor("#CBD5E1")
        }
        musicRepeatBtn.setColorFilter(repColor)
        musicNextBtn.alpha = if (ctrl.hasNextMediaItem()) 1.0f else 0.4f
    }

    private fun showUpNextQueueDialog() {
        val ctrl = mediaController ?: return
        val count = ctrl.mediaItemCount
        if (count == 0) return
        val curIdx = ctrl.currentMediaItemIndex
        val names = Array(count) { i ->
            val raw = ctrl.getMediaItemAt(i).mediaMetadata.title?.toString() ?: "Track ${i + 1}"
            (if (i == curIdx) "▶ " else "${i + 1}. ") + cleanTrackName(raw)
        }
        AlertDialog.Builder(this)
            .setTitle("Up Next Queue ($count)")
            .setItems(names) { _, which -> ctrl.seekTo(which, 0L); ctrl.play() }
            .setNegativeButton("Close", null)
            .show()
    }

    private fun setupInvisibleGestures() {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val maxVol = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)

        val scaleDetector = ScaleGestureDetector(this, object : ScaleGestureDetector.SimpleOnScaleGestureListener() {
            override fun onScale(detector: ScaleGestureDetector): Boolean {
                if (isScreenLocked || isMusicUiVisible) return true
                if (detector.scaleFactor > 1.07f && resizeIndex != 1) {
                    resizeIndex = 1; playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_ZOOM; resizeBtn.text = "Zoom"; showHud("Curved Full Zoom")
                } else if (detector.scaleFactor < 0.93f && resizeIndex != 0) {
                    resizeIndex = 0; playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_FIT; resizeBtn.text = "Fit"; showHud("Original Fit")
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
                if (isScreenLocked) { unlockScreenBtn.visibility = View.VISIBLE; return true }
                if (playerView.isControllerFullyVisible) playerView.hideController() else playerView.showController()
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
                    e.x < w * 0.35f -> { ctrl.seekTo((ctrl.currentPosition - 10_000L).coerceAtLeast(0L)); showHud("<< -10s") }
                    e.x > w * 0.65f -> {
                        val dur = ctrl.duration
                        val target = if (dur > 0) (ctrl.currentPosition + 10_000L).coerceAtMost(dur) else ctrl.currentPosition + 10_000L
                        ctrl.seekTo(target); showHud("+10s >>")
                    }
                    else -> { if (ctrl.isPlaying) { ctrl.pause(); showHud("Paused") } else { ctrl.play(); showHud("Playing") } }
                }
                return true
            }

            override fun onScroll(e1: MotionEvent?, e2: MotionEvent, dX: Float, dY: Float): Boolean {
                if (isScreenLocked || e1 == null || activeGesture == GestureMode.HOLD_2X) return true
                val w = playerView.width.coerceAtLeast(1).toFloat()
                val h = playerView.height.coerceAtLeast(1).toFloat()
                if (e1.x < edgeMarginPx || e1.x > w - edgeMarginPx) return false

                if (activeGesture == GestureMode.NONE) {
                    activeGesture = if (abs(e2.x - e1.x) > abs(e2.y - e1.y)) GestureMode.SEEK
                    else if (e1.x < w / 2f) GestureMode.BRIGHTNESS else GestureMode.VOLUME
                }

                when (activeGesture) {
                    GestureMode.BRIGHTNESS -> {
                        val next = (startBrightness + (e1.y - e2.y) / (h * 0.65f)).coerceIn(0.02f, 1.0f)
                        val lp = window.attributes; lp.screenBrightness = next; window.attributes = lp
                        showHudPersistent("Brightness  ${(next * 100).toInt()}%")
                    }
                    GestureMode.VOLUME -> {
                        val nextVol = (startVolumeFloat + (e1.y - e2.y) / (h * 0.65f) * maxVol).toInt().coerceIn(0, maxVol)
                        audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, nextVol, 0)
                        showHudPersistent("Volume  ${(nextVol * 100) / maxVol}%")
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
            if (!scaleDetector.isInProgress) gestureDetector.onTouchEvent(event)
            if (event.action == MotionEvent.ACTION_UP || event.action == MotionEvent.ACTION_CANCEL) {
                when (activeGesture) {
                    GestureMode.HOLD_2X -> { mediaController?.setPlaybackSpeed(speedBeforeHold); gestureHud.visibility = View.GONE }
                    GestureMode.SEEK -> { mediaController?.seekTo(seekTargetPosMs); scheduleHideHud() }
                    GestureMode.BRIGHTNESS, GestureMode.VOLUME -> scheduleHideHud()
                    else -> Unit
                }
                activeGesture = GestureMode.NONE
            }
            isScreenLocked
        }
    }

    private fun showHudPersistent(text: String) {
        uiHandler.removeCallbacks(hideHudRunnable); gestureHud.text = text; gestureHud.visibility = View.VISIBLE
    }
    private fun showHud(text: String) { showHudPersistent(text); scheduleHideHud() }
    private fun scheduleHideHud() { uiHandler.removeCallbacks(hideHudRunnable); uiHandler.postDelayed(hideHudRunnable, 750L) }

    private fun setupButtons() {
        findViewById<MaterialButton>(R.id.backBtn).setOnClickListener { finish() }
        dspBtn.setOnClickListener { StudioAudioEngine.showMasteringConsole(this) { dspBtn.text = StudioAudioEngine.currentMode.label; refreshMusicMetaLine() } }
        findViewById<MaterialButton>(R.id.tracksBtn).setOnClickListener { showTracksAndSubtitleStyleDialog() }
        nightDimBtn.setOnClickListener {
            nightDimLevel = (nightDimLevel + 1) % 3
            when (nightDimLevel) {
                0 -> { nightDimOverlay.setBackgroundColor(Color.TRANSPARENT); nightDimBtn.text = "Dim: OFF" }
                1 -> { nightDimOverlay.setBackgroundColor(Color.parseColor("#4D180C00")); nightDimBtn.text = "Dim: 30%" }
                2 -> { nightDimOverlay.setBackgroundColor(Color.parseColor("#8C080400")); nightDimBtn.text = "Dim: 55%" }
            }
        }
        audioModeBtn.setOnClickListener { audioOnlyMode = !audioOnlyMode; setMusicUiVisible(audioOnlyMode) }
        findViewById<MaterialButton>(R.id.pipBtn).setOnClickListener {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                audioOnlyMode = false; setMusicUiVisible(false)
                enterPictureInPictureMode(PictureInPictureParams.Builder().build())
            }
        }
        speedBtn.setOnClickListener {
            speedIndex = (speedIndex + 1) % speeds.size
            val s = speeds[speedIndex]; mediaController?.setPlaybackSpeed(s); speedBtn.text = "${s}x"; showHud("Speed: ${s}x")
        }
        resizeBtn.setOnClickListener {
            resizeIndex = (resizeIndex + 1) % 3
            when (resizeIndex) {
                0 -> { playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_FIT; resizeBtn.text = "Fit" }
                1 -> { playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_ZOOM; resizeBtn.text = "Zoom" }
                2 -> { playerView.resizeMode = AspectRatioFrameLayout.RESIZE_MODE_FILL; resizeBtn.text = "Fill" }
            }
        }
        findViewById<MaterialButton>(R.id.lockScreenBtn).setOnClickListener { setScreenLock(true) }
        unlockScreenBtn.setOnClickListener { setScreenLock(false) }
        findViewById<MaterialButton>(R.id.rotateBtn).setOnClickListener {
            requestedOrientation = if (resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE)
                ActivityInfo.SCREEN_ORIENTATION_PORTRAIT else ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE
        }
    }

    private fun setScreenLock(locked: Boolean) {
        isScreenLocked = locked
        if (!isMusicUiVisible) {
            topBar.visibility = if (locked) View.GONE else View.VISIBLE
            bottomControls.visibility = if (locked) View.GONE else View.VISIBLE
        }
        unlockScreenBtn.visibility = if (locked) View.VISIBLE else View.GONE
        playerView.useController = !locked
        if (locked) playerView.hideController()
    }

    private fun showSleepTimerDialog() {
        val options = arrayOf("Turn OFF", "5 Minutes", "15 Minutes", "30 Minutes", "45 Minutes", "60 Minutes")
        val mins = intArrayOf(0, 5, 15, 30, 45, 60)
        AlertDialog.Builder(this).setTitle("Sleep Timer").setItems(options) { _, w ->
            PlaybackService.setSleepTimerMinutes(mins[w])
            showHud(if (mins[w] == 0) "Sleep OFF" else "Sleep: ${mins[w]}m")
        }.show()
    }

    private fun showTracksAndSubtitleStyleDialog() {
        val ctrl = mediaController ?: return
        val actions = mutableListOf("+ Load External Subtitle (.SRT / .VTT)", "Subtitle Size", "Subtitle Color", "Subtitles OFF")
        val handlers = mutableListOf<() -> Unit>(
            { pickSubtitleLauncher.launch(arrayOf("*/*")) },
            { subScale = if (subScale < 1.0f) 1.0f else if (subScale < 1.3f) 1.35f else 0.8f; applySubtitleStyle() },
            { subColor = if (subColor == Color.WHITE) Color.YELLOW else Color.WHITE; applySubtitleStyle() },
            { ctrl.trackSelectionParameters = ctrl.trackSelectionParameters.buildUpon().setTrackTypeDisabled(C.TRACK_TYPE_TEXT, true).build() }
        )
        for (group in ctrl.currentTracks.groups) {
            if (group.type == C.TRACK_TYPE_TEXT || group.type == C.TRACK_TYPE_AUDIO) {
                for (i in 0 until group.length) {
                    val fmt = group.getTrackFormat(i)
                    val prefix = if (group.type == C.TRACK_TYPE_TEXT) "Sub" else "Audio"
                    val label = "$prefix: ${fmt.label ?: fmt.language ?: "Track ${i + 1}"}${if (group.isTrackSelected(i)) " [ON]" else ""}"
                    actions.add(label)
                    handlers.add {
                        ctrl.trackSelectionParameters = ctrl.trackSelectionParameters.buildUpon()
                            .setTrackTypeDisabled(group.type, false)
                            .setOverrideForType(TrackSelectionOverride(group.mediaTrackGroup, i))
                            .build()
                    }
                }
            }
        }
        AlertDialog.Builder(this).setTitle("Subtitles & Audio Tracks").setItems(actions.toTypedArray()) { _, w -> handlers[w]() }.show()
    }

    private fun applySubtitleStyle() {
        playerView.subtitleView?.apply {
            setStyle(CaptionStyleCompat(subColor, Color.parseColor("#80000000"), Color.TRANSPARENT, CaptionStyleCompat.EDGE_TYPE_OUTLINE, Color.BLACK, null))
            setFractionalTextSize(SubtitleView.DEFAULT_TEXT_SIZE_FRACTION * subScale)
            setBottomPaddingFraction(0.08f)
        }
    }

    private fun attachExternalSubtitle(subUri: Uri) {
        val ctrl = mediaController ?: return
        val item = ctrl.currentMediaItem ?: return
        val mime = if (subUri.toString().lowercase().endsWith(".vtt")) MimeTypes.TEXT_VTT else MimeTypes.APPLICATION_SUBRIP
        val sub = MediaItem.SubtitleConfiguration.Builder(subUri).setMimeType(mime).setSelectionFlags(C.SELECTION_FLAG_DEFAULT).build()
        val pos = ctrl.currentPosition; val playing = ctrl.isPlaying; val idx = ctrl.currentMediaItemIndex
        ctrl.trackSelectionParameters = ctrl.trackSelectionParameters.buildUpon().setTrackTypeDisabled(C.TRACK_TYPE_TEXT, false).build()
        ctrl.replaceMediaItem(idx, item.buildUpon().setSubtitleConfigurations(listOf(sub)).build())
        ctrl.seekTo(idx, pos); if (playing) ctrl.play()
    }

    private fun updateCodecInfoBadge(tracks: Tracks) {
        var videoPart = ""; var audioPart = ""; var hasVideo = false
        for (group in tracks.groups) {
            if (!group.isSelected) continue
            for (i in 0 until group.length) {
                if (!group.isTrackSelected(i)) continue
                val fmt = group.getTrackFormat(i)
                if (group.type == C.TRACK_TYPE_VIDEO) {
                    hasVideo = true
                    videoPart = "${if (fmt.height >= 2160) "4K" else "${fmt.height}p"} ${shortCodecName(fmt.sampleMimeType)}"
                } else if (group.type == C.TRACK_TYPE_AUDIO) {
                    val sr = if (fmt.sampleRate > 0) "${fmt.sampleRate / 1000}kHz" else ""
                    audioPart = listOf(shortCodecName(fmt.sampleMimeType), sr).filter { it.isNotEmpty() }.joinToString(" ")
                }
            }
        }
        val combined = listOf(videoPart, audioPart).filter { it.isNotEmpty() }.joinToString(" • ")
        codecBadge.text = combined.ifEmpty { "32-bit Hi-Res Engine" }
        if (audioPart.isNotEmpty()) currentAudioCodecText = audioPart
        refreshMusicMetaLine()
        if (hasVideo) { currentMediaHasVideo = true; if (!audioOnlyMode) setMusicUiVisible(false) }
        else if (audioPart.isNotEmpty()) { currentMediaHasVideo = false; setMusicUiVisible(true) }
    }

    private fun shortCodecName(mime: String?): String = when (mime?.lowercase()) {
        "video/hevc" -> "HEVC"; "video/avc" -> "H.264"; "audio/eac3", "audio/eac3-joc" -> "EAC3"
        "audio/ac3" -> "AC3"; "audio/vnd.dts", "audio/vnd.dts.hd" -> "DTS"; "audio/flac" -> "FLAC"
        "audio/alac" -> "ALAC"; "audio/raw" -> "WAV"; "audio/opus" -> "Opus"; "audio/mpeg" -> "MP3"
        else -> mime?.substringAfter("/")?.uppercase() ?: "MEDIA"
    }

    private fun saveResumePosition(ctrl: MediaController?) {
        val u = ctrl?.currentMediaItem?.localConfiguration?.uri?.toString() ?: return
        val pos = ctrl.currentPosition; val dur = ctrl.duration
        val prefs = getSharedPreferences("ultraplayer_resume", Context.MODE_PRIVATE)
        if (dur > 15_000L && pos > 5_000L && pos < dur - 8_000L) prefs.edit().putLong(u, pos).apply()
        else if (dur > 0L && pos >= dur - 8_000L) prefs.edit().remove(u).apply()
    }

    override fun onStart() {
        super.onStart()
        uiHandler.post(tickerRunnable)
        val token = SessionToken(this, ComponentName(this, PlaybackService::class.java))
        controllerFuture = MediaController.Builder(this, token).buildAsync()
        controllerFuture?.addListener({
            try {
                val ctrl = controllerFuture?.get() ?: return@addListener
                mediaController = ctrl; playerView.player = ctrl; syncMusicTransportState(ctrl)
                ctrl.addListener(object : Player.Listener {
                    override fun onMediaItemTransition(mediaItem: MediaItem?, reason: Int) {
                        val t = mediaItem?.mediaMetadata?.title?.toString() ?: "Media"
                        val u = mediaItem?.localConfiguration?.uri
                        playerTitle.text = t; audioOverlayTitle.text = cleanTrackName(t)
                        updateLikeIcon(u?.toString()); loadArtworkAndMetadata(u, cleanTrackName(t))
                        syncMusicTransportState(ctrl)
                    }
                    override fun onIsPlayingChanged(isPlaying: Boolean) { syncMusicTransportState(ctrl) }
                    override fun onTracksChanged(tracks: Tracks) { updateCodecInfoBadge(tracks) }
                })
                if (shouldLoadQueue && queueUris.isNotEmpty()) loadQueueIntoController(ctrl)
                else {
                    val cur = ctrl.currentMediaItem
                    val t = ctrl.mediaMetadata.title?.toString()
                    if (!t.isNullOrEmpty()) {
                        playerTitle.text = t; audioOverlayTitle.text = cleanTrackName(t)
                        updateLikeIcon(cur?.localConfiguration?.uri?.toString())
                        loadArtworkAndMetadata(cur?.localConfiguration?.uri, cleanTrackName(t))
                    }
                    updateCodecInfoBadge(ctrl.currentTracks)
                }
            } catch (e: Exception) { Toast.makeText(this, "Error: ${e.message}", Toast.LENGTH_SHORT).show() }
        }, ContextCompat.getMainExecutor(this))
    }

    private fun loadQueueIntoController(ctrl: MediaController) {
        saveResumePosition(ctrl)
        val items = queueUris.mapIndexed { i, uri ->
            MediaItem.Builder().setUri(uri)
                .setMediaMetadata(MediaMetadata.Builder().setTitle(queueTitles.getOrElse(i) { "Media ${i + 1}" }).build())
                .build()
        }
        val resumeMs = getSharedPreferences("ultraplayer_resume", Context.MODE_PRIVATE).getLong(queueUris[startIndex].toString(), 0L)
        ctrl.setMediaItems(items, startIndex, resumeMs); ctrl.prepare(); ctrl.play(); syncMusicTransportState(ctrl)
        shouldLoadQueue = false
    }

    override fun onPictureInPictureModeChanged(isInPip: Boolean, newConfig: Configuration) {
        super.onPictureInPictureModeChanged(isInPip, newConfig)
        val vis = if (isInPip || isScreenLocked || isMusicUiVisible) View.GONE else View.VISIBLE
        topBar.visibility = vis; bottomControls.visibility = vis
        playerView.useController = !isInPip && !isScreenLocked
    }

    override fun onStop() {
        super.onStop()
        uiHandler.removeCallbacks(tickerRunnable); uiHandler.removeCallbacks(hideHudRunnable)
        saveResumePosition(mediaController)
        val isInPip = Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && isInPictureInPictureMode
        if (!backgroundPlayEnabled && !isInPip && !isChangingConfigurations) mediaController?.pause()
        playerView.player = null
        controllerFuture?.let { MediaController.releaseFuture(it) }
        controllerFuture = null; mediaController = null
    }

    override fun onDestroy() { artExecutor.shutdownNow(); super.onDestroy() }

    private fun formatMs(ms: Long): String {
        val s = (ms / 1000L).coerceAtLeast(0L)
        return if (s >= 3600) String.format("%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
        else String.format("%d:%02d", s / 60, s % 60)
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
import android.graphics.drawable.GradientDrawable
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.text.Editable
import android.text.TextWatcher
import android.view.Gravity
import android.view.View
import android.widget.EditText
import android.widget.ImageButton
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
import com.google.common.util.concurrent.ListenableFuture
import java.util.Calendar
import java.util.concurrent.Executors

class MainActivity : AppCompatActivity() {

    private val scanExecutor = Executors.newSingleThreadExecutor()

    private lateinit var tabHome: View
    private lateinit var tabSearch: View
    private lateinit var tabLibrary: View

    private lateinit var greetingText: TextView
    private lateinit var homePillsContainer: LinearLayout
    private lateinit var homeQuickGrid: LinearLayout
    private lateinit var homeSectionTitle: TextView
    private lateinit var homeEmptyText: TextView
    private lateinit var homeListContainer: LinearLayout

    private lateinit var globalSearchInput: EditText
    private lateinit var searchCountText: TextView
    private lateinit var searchResultsContainer: LinearLayout

    private lateinit var libraryPillsContainer: LinearLayout
    private lateinit var librarySearchInput: EditText
    private lateinit var libraryQuickRows: LinearLayout
    private lateinit var libraryListHeader: TextView
    private lateinit var libraryListContainer: LinearLayout

    private lateinit var miniPlayerCard: LinearLayout
    private lateinit var miniPlayerTitle: TextView
    private lateinit var miniPlayerSub: TextView
    private lateinit var miniLikeBtn: ImageButton
    private lateinit var miniPlayPauseBtn: ImageButton
    private lateinit var miniNextBtn: ImageButton

    private var controllerFuture: ListenableFuture<MediaController>? = null
    private var mediaController: MediaController? = null

    private data class MediaEntry(
        val title: String,
        val uri: Uri,
        val subtitle: String,
        val durationMs: Long,
        val isAudio: Boolean,
        val badge: String
    )

    private var allAudio: List<MediaEntry> = emptyList()
    private var allVideos: List<MediaEntry> = emptyList()
    private var homeFilter = "All"
    private var libraryFilter = "Songs"

    private val pickAnyMediaLauncher = registerForActivityResult(
        ActivityResultContracts.OpenDocument()
    ) { uri: Uri? ->
        if (uri != null) {
            try { contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION) } catch (_: Exception) {}
            openSingleInPlayer(uri, getFileNameFromUri(uri))
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        bindViews()
        setupGreeting()
        setupNavigation()
        setupInputs()
        requestMediaPermissions()
        AppUpdater.checkForUpdate(this, silent = true)
    }

    override fun onStart() {
        super.onStart()
        connectMiniPlayer()
        renderLibraryTab()
    }

    override fun onStop() {
        super.onStop()
        controllerFuture?.let { MediaController.releaseFuture(it) }
        controllerFuture = null
        mediaController = null
    }

    private fun bindViews() {
        tabHome = findViewById(R.id.tabHome)
        tabSearch = findViewById(R.id.tabSearch)
        tabLibrary = findViewById(R.id.tabLibrary)

        greetingText = findViewById(R.id.greetingText)
        homePillsContainer = findViewById(R.id.homePillsContainer)
        homeQuickGrid = findViewById(R.id.homeQuickGrid)
        homeSectionTitle = findViewById(R.id.homeSectionTitle)
        homeEmptyText = findViewById(R.id.homeEmptyText)
        homeListContainer = findViewById(R.id.homeListContainer)

        globalSearchInput = findViewById(R.id.globalSearchInput)
        searchCountText = findViewById(R.id.searchCountText)
        searchResultsContainer = findViewById(R.id.searchResultsContainer)

        libraryPillsContainer = findViewById(R.id.libraryPillsContainer)
        librarySearchInput = findViewById(R.id.librarySearchInput)
        libraryQuickRows = findViewById(R.id.libraryQuickRows)
        libraryListHeader = findViewById(R.id.libraryListHeader)
        libraryListContainer = findViewById(R.id.libraryListContainer)

        miniPlayerCard = findViewById(R.id.miniPlayerCard)
        miniPlayerTitle = findViewById(R.id.miniPlayerTitle)
        miniPlayerSub = findViewById(R.id.miniPlayerSub)
        miniLikeBtn = findViewById(R.id.miniLikeBtn)
        miniPlayPauseBtn = findViewById(R.id.miniPlayPauseBtn)
        miniNextBtn = findViewById(R.id.miniNextBtn)

        findViewById<ImageButton>(R.id.homeDspBtn).setOnClickListener {
            StudioAudioEngine.showMasteringConsole(this)
        }
        val openSettings = View.OnClickListener { showSettingsMenu() }
        findViewById<ImageButton>(R.id.homeSettingsBtn).setOnClickListener(openSettings)
        findViewById<ImageButton>(R.id.searchSettingsBtn).setOnClickListener(openSettings)
        findViewById<ImageButton>(R.id.librarySettingsBtn).setOnClickListener(openSettings)

        findViewById<MaterialButton>(R.id.homeShuffleAllBtn).setOnClickListener {
            val pool = getHomePool()
            if (pool.isNotEmpty()) openQueueInPlayer(pool.shuffled(), 0)
        }
    }

    private fun setupGreeting() {
        val hr = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)
        greetingText.text = when {
            hr < 12 -> "Good Morning"
            hr < 17 -> "Good Afternoon"
            else -> "Good Evening"
        }
    }

    private fun setupNavigation() {
        val bottomNav = findViewById<BottomNavigationView>(R.id.bottomNav)
        bottomNav.setOnItemSelectedListener { item ->
            tabHome.visibility = if (item.itemId == R.id.nav_home) View.VISIBLE else View.GONE
            tabSearch.visibility = if (item.itemId == R.id.nav_search) View.VISIBLE else View.GONE
            tabLibrary.visibility = if (item.itemId == R.id.nav_library) View.VISIBLE else View.GONE
            if (item.itemId == R.id.nav_library) renderLibraryTab()
            true
        }
    }

    private fun setupInputs() {
        globalSearchInput.addTextChangedListener(simpleTextWatcher { renderSearchTab() })
        librarySearchInput.addTextChangedListener(simpleTextWatcher { renderLibraryTab() })
    }

    private fun showSettingsMenu() {
        val prefs = getSharedPreferences("ultraplayer_prefs", Context.MODE_PRIVATE)
        val bgOn = prefs.getBoolean("bg_play_default", true)
        val skipOn = PlaybackService.skipSilence
        val remSleep = PlaybackService.getRemainingSleepMs()
        val sleepLabel = if (remSleep > 0L) "${(remSleep / 60_000L) + 1} min left" else "OFF"

        val items = arrayOf(
            "Studio & Theater DSP  (${StudioAudioEngine.currentMode.label})",
            "Background Play:  ${if (bgOn) "ON" else "OFF"}",
            "Skip Silence:  ${if (skipOn) "ON" else "OFF"}",
            "Sleep Timer:  $sleepLabel",
            "Open File from Storage (+ File)",
            "Play Direct Stream URL",
            "Refresh Media Library",
            "Check for App Update"
        )

        AlertDialog.Builder(this)
            .setTitle("Settings & Audio Functions")
            .setItems(items) { _, which ->
                when (which) {
                    0 -> StudioAudioEngine.showMasteringConsole(this)
                    1 -> {
                        val next = !bgOn
                        prefs.edit().putBoolean("bg_play_default", next).apply()
                        Toast.makeText(this, "Background Play: ${if (next) "ON" else "OFF"}", Toast.LENGTH_SHORT).show()
                    }
                    2 -> {
                        val next = !skipOn
                        PlaybackService.setSkipSilenceEnabled(next)
                        Toast.makeText(this, "Skip Silence: ${if (next) "ON" else "OFF"}", Toast.LENGTH_SHORT).show()
                    }
                    3 -> {
                        val opts = arrayOf("Turn OFF", "5 Minutes", "15 Minutes", "30 Minutes", "45 Minutes", "60 Minutes")
                        val mins = intArrayOf(0, 5, 15, 30, 45, 60)
                        AlertDialog.Builder(this).setTitle("Sleep Timer").setItems(opts) { _, w ->
                            PlaybackService.setSleepTimerMinutes(mins[w])
                            Toast.makeText(this, if (mins[w] == 0) "Sleep Timer OFF" else "Sleep: ${mins[w]}m", Toast.LENGTH_SHORT).show()
                        }.show()
                    }
                    4 -> pickAnyMediaLauncher.launch(arrayOf("*/*"))
                    5 -> {
                        val input = EditText(this).apply { hint = "https://... (.mp4, .mkv, .flac, .m3u8)"; setSingleLine(true) }
                        AlertDialog.Builder(this).setTitle("Direct Stream URL").setView(input)
                            .setPositiveButton("Play") { _, _ ->
                                val url = input.text.toString().trim()
                                if (url.isNotEmpty()) openSingleInPlayer(Uri.parse(url), "Direct Stream")
                            }.setNegativeButton("Cancel", null).show()
                    }
                    6 -> { scanAllMedia(); Toast.makeText(this, "Refreshing library...", Toast.LENGTH_SHORT).show() }
                    7 -> AppUpdater.checkForUpdate(this, silent = false)
                }
            }
            .setNegativeButton("Close", null)
            .show()
    }

    private fun requestMediaPermissions() {
        val perms = mutableListOf<String>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_MEDIA_VIDEO) != PackageManager.PERMISSION_GRANTED) perms.add(Manifest.permission.READ_MEDIA_VIDEO)
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_MEDIA_AUDIO) != PackageManager.PERMISSION_GRANTED) perms.add(Manifest.permission.READ_MEDIA_AUDIO)
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) perms.add(Manifest.permission.POST_NOTIFICATIONS)
        } else if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
            perms.add(Manifest.permission.READ_EXTERNAL_STORAGE)
        }
        if (perms.isNotEmpty()) ActivityCompat.requestPermissions(this, perms.toTypedArray(), 201) else scanAllMedia()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 201) scanAllMedia()
    }

    private fun scanAllMedia() {
        scanExecutor.execute {
            val audios = queryPhoneAudio()
            val videos = queryPhoneVideos()
            runOnUiThread {
                allAudio = audios
                allVideos = videos
                renderHomeTab()
                renderSearchTab()
                renderLibraryTab()
            }
        }
    }

    private fun queryPhoneAudio(): List<MediaEntry> {
        val list = mutableListOf<MediaEntry>()
        val proj = arrayOf(MediaStore.Audio.Media._ID, MediaStore.Audio.Media.DISPLAY_NAME, MediaStore.Audio.Media.ARTIST, MediaStore.Audio.Media.DURATION)
        try {
            contentResolver.query(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, proj, "${MediaStore.Audio.Media.SIZE} > 20000", null, "${MediaStore.Audio.Media.DATE_MODIFIED} DESC")?.use { c ->
                val idC = c.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
                val nameC = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DISPLAY_NAME)
                val artC = c.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)
                val durC = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)
                while (c.moveToNext()) {
                    val name = c.getString(nameC) ?: "Song"
                    val artist = c.getString(artC)?.takeIf { it != "<unknown>" } ?: "Music"
                    val ext = name.substringAfterLast('.', "MP3").uppercase()
                    val uri = ContentUris.withAppendedId(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, c.getLong(idC))
                    list.add(MediaEntry(cleanName(name), uri, artist, c.getLong(durC), true, ext))
                }
            }
        } catch (_: Exception) {}
        return list
    }

    private fun queryPhoneVideos(): List<MediaEntry> {
        val list = mutableListOf<MediaEntry>()
        val proj = arrayOf(MediaStore.Video.Media._ID, MediaStore.Video.Media.DISPLAY_NAME, MediaStore.Video.Media.BUCKET_DISPLAY_NAME, MediaStore.Video.Media.DURATION)
        try {
            contentResolver.query(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, proj, null, null, "${MediaStore.Video.Media.DATE_MODIFIED} DESC")?.use { c ->
                val idC = c.getColumnIndexOrThrow(MediaStore.Video.Media._ID)
                val nameC = c.getColumnIndexOrThrow(MediaStore.Video.Media.DISPLAY_NAME)
                val bC = c.getColumnIndexOrThrow(MediaStore.Video.Media.BUCKET_DISPLAY_NAME)
                val durC = c.getColumnIndexOrThrow(MediaStore.Video.Media.DURATION)
                while (c.moveToNext()) {
                    val name = c.getString(nameC) ?: "Video"
                    val folder = c.getString(bC) ?: "Videos"
                    val ext = name.substringAfterLast('.', "MP4").uppercase()
                    val uri = ContentUris.withAppendedId(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, c.getLong(idC))
                    list.add(MediaEntry(cleanName(name), uri, folder, c.getLong(durC), false, ext))
                }
            }
        } catch (_: Exception) {}
        return list
    }

    private fun getHomePool(): List<MediaEntry> = when (homeFilter) {
        "Music" -> allAudio
        "Videos" -> allVideos
        "Liked" -> (allAudio + allVideos).filter { LikedStore.isLiked(this, it.uri.toString()) }
        else -> allAudio + allVideos
    }

    private fun renderHomeTab() {
        renderPills(homePillsContainer, listOf("All", "Music", "Videos", "Liked"), homeFilter) { chosen ->
            homeFilter = chosen
            renderHomeTab()
        }

        val pool = getHomePool()
        homeEmptyText.visibility = if (pool.isEmpty()) View.VISIBLE else View.GONE
        homeSectionTitle.text = if (homeFilter == "All") "Recently Added" else homeFilter

        // 2-Column Quick Grid (top 8 items, Gaana style)
        homeQuickGrid.removeAllViews()
        val topItems = pool.take(8)
        var i = 0
        while (i < topItems.size) {
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                lp.bottomMargin = 18
                layoutParams = lp
            }
            row.addView(buildQuickGridTile(topItems[i], i, pool, true))
            if (i + 1 < topItems.size) {
                row.addView(buildQuickGridTile(topItems[i + 1], i + 1, pool, false))
            } else {
                row.addView(View(this).apply { layoutParams = LinearLayout.LayoutParams(0, 1, 1f) })
            }
            homeQuickGrid.addView(row)
            i += 2
        }

        // Full List below
        homeListContainer.removeAllViews()
        pool.take(120).forEachIndexed { idx, entry ->
            homeListContainer.addView(buildMediaRow(entry) { openQueueInPlayer(pool, idx) })
        }
    }

    private fun buildQuickGridTile(entry: MediaEntry, idx: Int, pool: List<MediaEntry>, isLeft: Boolean): View {
        val card = MaterialCardView(this).apply {
            setCardBackgroundColor(Color.parseColor("#141830"))
            radius = 20f
            val lp = LinearLayout.LayoutParams(0, (56 * resources.displayMetrics.density).toInt(), 1f)
            if (isLeft) lp.marginEnd = 14
            layoutParams = lp
            setOnClickListener { openQueueInPlayer(pool, idx) }
        }
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        val thumb = TextView(this).apply {
            text = if (entry.isAudio) "♪" else "▶"
            gravity = Gravity.CENTER
            textSize = 18f
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.parseColor(if (entry.isAudio) "#6A1051" else "#1D4ED8"))
            layoutParams = LinearLayout.LayoutParams((52 * resources.displayMetrics.density).toInt(), LinearLayout.LayoutParams.MATCH_PARENT)
        }
        val txt = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(20, 6, 16, 6)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        txt.addView(TextView(this).apply {
            text = entry.title; setTextColor(Color.WHITE); textSize = 12.5f; maxLines = 1
            ellipsize = android.text.TextUtils.TruncateAt.END; setTypeface(null, Typeface.BOLD)
        })
        txt.addView(TextView(this).apply {
            text = entry.subtitle; setTextColor(Color.parseColor("#8E92B2")); textSize = 10.5f; maxLines = 1
            ellipsize = android.text.TextUtils.TruncateAt.END
        })
        row.addView(thumb); row.addView(txt); card.addView(row)
        return card
    }

    private fun renderSearchTab() {
        val q = globalSearchInput.text.toString().trim().lowercase()
        val combined = allAudio + allVideos
        val filtered = if (q.isEmpty()) combined else combined.filter {
            it.title.lowercase().contains(q) || it.subtitle.lowercase().contains(q) || it.badge.lowercase().contains(q)
        }
        searchCountText.text = if (q.isEmpty()) "All Media (${filtered.size})" else "Results (${filtered.size})"
        searchResultsContainer.removeAllViews()
        filtered.take(150).forEachIndexed { idx, entry ->
            searchResultsContainer.addView(buildMediaRow(entry) { openQueueInPlayer(filtered, idx) })
        }
    }

    private fun renderLibraryTab() {
        renderPills(libraryPillsContainer, listOf("Songs", "Videos", "Liked"), libraryFilter) { chosen ->
            libraryFilter = chosen
            renderLibraryTab()
        }

        // Quick Summary Rows (Liked Songs, All Songs, All Videos)
        libraryQuickRows.removeAllViews()
        val likedCount = (allAudio + allVideos).count { LikedStore.isLiked(this, it.uri.toString()) }
        libraryQuickRows.addView(buildLibrarySummaryRow("♥", "#2E9E5B", "Liked Songs", "$likedCount Tracks") {
            libraryFilter = "Liked"; renderLibraryTab()
        })
        libraryQuickRows.addView(buildLibrarySummaryRow("♪", "#1E8E6E", "All Songs", "${allAudio.size} Songs") {
            libraryFilter = "Songs"; renderLibraryTab()
        })
        libraryQuickRows.addView(buildLibrarySummaryRow("▶", "#6D28D9", "All Videos", "${allVideos.size} Videos") {
            libraryFilter = "Videos"; renderLibraryTab()
        })

        val q = librarySearchInput.text.toString().trim().lowercase()
        val base = when (libraryFilter) {
            "Videos" -> allVideos
            "Liked" -> (allAudio + allVideos).filter { LikedStore.isLiked(this, it.uri.toString()) }
            else -> allAudio
        }
        val filtered = if (q.isEmpty()) base else base.filter { it.title.lowercase().contains(q) || it.subtitle.lowercase().contains(q) }
        libraryListHeader.text = "$libraryFilter (${filtered.size})"
        libraryListContainer.removeAllViews()
        filtered.take(150).forEachIndexed { idx, entry ->
            libraryListContainer.addView(buildMediaRow(entry) { openQueueInPlayer(filtered, idx) })
        }
    }

    private fun buildLibrarySummaryRow(icon: String, colorHex: String, title: String, sub: String, onClick: () -> Unit): View {
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(0, 14, 0, 14)
            setOnClickListener { onClick() }
        }
        val box = TextView(this).apply {
            text = icon; textSize = 20f; gravity = Gravity.CENTER; setTextColor(Color.WHITE)
            background = GradientDrawable().apply { setColor(Color.parseColor(colorHex)); cornerRadius = 22f }
            val sz = (48 * resources.displayMetrics.density).toInt()
            layoutParams = LinearLayout.LayoutParams(sz, sz)
        }
        val txt = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL; setPadding(30, 0, 0, 0)
        }
        txt.addView(TextView(this).apply { text = title; setTextColor(Color.WHITE); textSize = 15.5f; setTypeface(null, Typeface.BOLD) })
        txt.addView(TextView(this).apply { text = sub; setTextColor(Color.parseColor("#8E92B2")); textSize = 12.5f })
        row.addView(box); row.addView(txt)
        return row
    }

    private fun buildMediaRow(entry: MediaEntry, onClick: () -> Unit): View {
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(0, 16, 0, 16)
            setOnClickListener { onClick() }
        }
        val iconBox = TextView(this).apply {
            text = if (entry.isAudio) "♪" else "▶"
            textSize = 17f; gravity = Gravity.CENTER; setTextColor(Color.WHITE)
            background = GradientDrawable().apply {
                setColor(Color.parseColor(if (entry.isAudio) "#1E1B3A" else "#162447"))
                cornerRadius = 20f
            }
            val sz = (46 * resources.displayMetrics.density).toInt()
            layoutParams = LinearLayout.LayoutParams(sz, sz)
        }
        val txt = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(28, 0, 16, 0)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        txt.addView(TextView(this).apply {
            text = entry.title; setTextColor(Color.WHITE); textSize = 14.5f; maxLines = 1
            ellipsize = android.text.TextUtils.TruncateAt.END; setTypeface(null, Typeface.BOLD)
        })
        txt.addView(TextView(this).apply {
            text = "${entry.subtitle}  •  ${entry.badge}  •  ${formatMs(entry.durationMs)}"
            setTextColor(Color.parseColor("#8E92B2")); textSize = 12f; maxLines = 1
            ellipsize = android.text.TextUtils.TruncateAt.END
        })
        row.addView(iconBox); row.addView(txt)
        return row
    }

    private fun renderPills(container: LinearLayout, labels: List<String>, active: String, onSelect: (String) -> Unit) {
        container.removeAllViews()
        for (lbl in labels) {
            val isSel = lbl == active
            val btn = MaterialButton(this).apply {
                text = lbl; textSize = 12.5f; insetTop = 0; insetBottom = 0; isAllCaps = false
                setBackgroundColor(Color.parseColor(if (isSel) "#FFFFFF" else "#181C38"))
                setTextColor(Color.parseColor(if (isSel) "#07091A" else "#E2E8F0"))
                cornerRadius = 50
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, (36 * resources.displayMetrics.density).toInt())
                lp.marginEnd = 20
                layoutParams = lp
                setOnClickListener { onSelect(lbl) }
            }
            container.addView(btn)
        }
    }

    private fun connectMiniPlayer() {
        val token = SessionToken(this, ComponentName(this, PlaybackService::class.java))
        controllerFuture = MediaController.Builder(this, token).buildAsync()
        controllerFuture?.addListener({
            try {
                val ctrl = controllerFuture?.get() ?: return@addListener
                mediaController = ctrl
                updateMiniPlayerUi(ctrl)
                ctrl.addListener(object : Player.Listener {
                    override fun onIsPlayingChanged(isPlaying: Boolean) { updateMiniPlayerUi(ctrl) }
                    override fun onMediaItemTransition(mediaItem: MediaItem?, reason: Int) { updateMiniPlayerUi(ctrl) }
                    override fun onPlaybackStateChanged(playbackState: Int) { updateMiniPlayerUi(ctrl) }
                })
                miniPlayerCard.setOnClickListener { startActivity(Intent(this, PlayerActivity::class.java)) }
                miniLikeBtn.setOnClickListener {
                    val u = ctrl.currentMediaItem?.localConfiguration?.uri?.toString()
                    LikedStore.toggle(this, u); updateMiniPlayerUi(ctrl); renderLibraryTab()
                }
                miniPlayPauseBtn.setOnClickListener { if (ctrl.isPlaying) ctrl.pause() else ctrl.play() }
                miniNextBtn.setOnClickListener { if (ctrl.hasNextMediaItem()) ctrl.seekToNextMediaItem() }
            } catch (_: Exception) {}
        }, ContextCompat.getMainExecutor(this))
    }

    private fun updateMiniPlayerUi(ctrl: MediaController) {
        if (ctrl.mediaItemCount > 0 && ctrl.playbackState != Player.STATE_IDLE) {
            miniPlayerCard.visibility = View.VISIBLE
            miniPlayerTitle.text = cleanName(ctrl.mediaMetadata.title?.toString() ?: "Now Playing")
            miniPlayerSub.text = "DSP: ${StudioAudioEngine.currentMode.label}"
            miniPlayPauseBtn.setImageResource(if (ctrl.isPlaying) R.drawable.ic_pause_white else R.drawable.ic_play_white)
            val liked = LikedStore.isLiked(this, ctrl.currentMediaItem?.localConfiguration?.uri?.toString())
            miniLikeBtn.setImageResource(if (liked) R.drawable.ic_heart_filled else R.drawable.ic_heart_outline)
        } else {
            miniPlayerCard.visibility = View.GONE
        }
    }

    private fun openSingleInPlayer(uri: Uri, title: String) {
        startActivity(Intent(this, PlayerActivity::class.java).apply {
            putExtra("MEDIA_URI", uri.toString()); putExtra("MEDIA_TITLE", title)
        })
    }

    private fun openQueueInPlayer(entries: List<MediaEntry>, startIdx: Int) {
        val capped = entries.take(150)
        val safeIdx = startIdx.coerceIn(0, (capped.size - 1).coerceAtLeast(0))
        startActivity(Intent(this, PlayerActivity::class.java).apply {
            putStringArrayListExtra("MEDIA_URIS", ArrayList(capped.map { it.uri.toString() }))
            putStringArrayListExtra("MEDIA_TITLES", ArrayList(capped.map { it.title }))
            putExtra("START_INDEX", safeIdx)
        })
    }

    private fun cleanName(name: String): String =
        name.replace(Regex("\\.(mp3|flac|wav|m4a|aac|ogg|opus|alac|mp4|mkv|webm)$", RegexOption.IGNORE_CASE), "").trim()

    private fun getFileNameFromUri(uri: Uri): String {
        contentResolver.query(uri, null, null, null, null)?.use { c ->
            val idx = c.getColumnIndex(OpenableColumns.DISPLAY_NAME)
            if (idx >= 0 && c.moveToFirst()) return c.getString(idx) ?: "Media"
        }
        return uri.lastPathSegment ?: "Media"
    }

    private fun formatMs(ms: Long): String {
        val s = (ms / 1000L).coerceAtLeast(0L)
        return if (s >= 3600) String.format("%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
        else String.format("%d:%02d", s / 60, s % 60)
    }

    private fun simpleTextWatcher(onChange: () -> Unit): TextWatcher = object : TextWatcher {
        override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
        override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) { onChange() }
        override fun afterTextChanged(s: Editable?) {}
    }
}
EOF
