Local patched telephony plugin.

Copy the contents of the telephony plugin (e.g., from your pub cache telephony-0.2.0) into this directory, preserving its folder structure.

After copying, ensure android/build.gradle (or build.gradle.kts) under this plugin contains a namespace in the android block, e.g.:

android {
    namespace "com.shounakmulay.telephony"
}
