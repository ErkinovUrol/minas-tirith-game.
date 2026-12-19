# MINAS TIRITH: THE LAST DEFENCE — Android build pack

Godot 4.3 project. Android export is configured for ARM64 devices (including Samsung Galaxy A56).

## Build APK without a local computer build setup
This project includes a GitHub Actions workflow at `.github/workflows/android-apk.yml`.
To use it, the ZIP must be uploaded to a GitHub repository:
1. Create a new empty repository on GitHub.
2. Upload/extract the contents of this ZIP into the repository (the `.github` folder must also be uploaded).
3. Open the repository's **Actions** tab.
4. Run **Build Android APK** (or push to `main`).
5. When the workflow completes, open its run and download the `Minas-Tirith-Android-APK` artifact.
6. Extract the artifact ZIP and install `MinasTirith-debug.apk` on the phone. Android may ask to allow installation from that source.

## Notes
- This workflow creates a debug APK, not a Play Store release.
- The workflow uses Godot 4.3 stable export templates and Android ARM64.
- APK build is not verified in this environment; the first GitHub Actions run may reveal configuration or engine issues that need fixing.
- A debug APK may show an installation warning because it is not distributed through Google Play.
- The current game still uses procedural placeholder meshes, not final high-detail art assets.
