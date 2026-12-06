# expense_tracker

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

    <application
        android:label="@string/app_name"
        android:name="${applicationName}"
        android:icon="@drawable/daily_expense_launcher"
        android:roundIcon="@drawable/daily_expense_launcher">

        val flutterApkDirectory = layout.buildDirectory.dir("outputs/flutter-apk")
val namedReleaseApk =
    "DailyExpenseTracker-${android.defaultConfig.versionName ?: "1.0.0"}.apk"

tasks.configureEach {
    if (name == "assembleRelease") {
        doLast {
            val standardApk = flutterApkDirectory.get().file("app-release.apk").asFile
            if (standardApk.isFile) {
                standardApk.copyTo(
                    target = standardApk.resolveSibling(namedReleaseApk),
                    overwrite = true,
                )
            }
        }
    }
}
