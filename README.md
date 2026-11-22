# Controller (Flutter)

Extract this zip OVER your project folder (D:\Code\Flutter_P\ps_cafe) and accept "replace".

Then:
1. Open android/gradle.properties and add this line at the end (not included here so your own settings are kept):
       kotlin.incremental=false
2. flutter clean
3. flutter pub get
4. flutter build apk --release
   -> build\app\outputs\flutter-apk\app-release.apk

Admin login: 01000000000 / admin123   (customers register in the app)
Folders in lib/: model, service, widgets, screens
