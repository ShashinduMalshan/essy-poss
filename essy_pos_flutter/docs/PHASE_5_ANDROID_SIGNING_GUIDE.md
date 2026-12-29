# Essy POS — Phase 5 Production Android Signing Readiness Guide

**Date:** 2026-12-29  
**Application ID:** `lk.essypos.essy_pos_flutter`  
**Current Release Signing Status:** **DEBUG-SIGNED (`CN=Android Debug`) — NOT PRODUCTION SIGNED**

---

## 1. Current Verified APK Signature

Verified via Android SDK `apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk`:
- **Signer DN:** `C=US, O=Android, CN=Android Debug`
- **V2 SHA-256 Digest:** `9d85a9f0243a4d1999ab5f0cbef397bf86d0d57680c3c456601a2ff7aa92d741`
- **Source:** `android/app/build.gradle` line 34 (`signingConfig = signingConfigs.debug`)

> **IMPORTANT:** No production keystore has been generated in this phase. Only generate a production keystore after explicit owner approval and store it strictly **outside** the Git repository.

---

## 2. Git Secret Protection (Completed in Phase 5)

Updated `essy_pos_flutter/.gitignore` to block accidental commits of signing material:
```gitignore
*.jks
*.keystore
*.p12
key.properties
android/key.properties
```

---

## 3. Step-by-Step Production Keystore Setup (When Approved)

### Step 1: Generate Upload/Release Keystore Outside Git
Store the keystore in a secure, encrypted offline directory (e.g., `~/essy-pos-secrets/essy-pos-release.jks`), never inside the repository:
```bash
mkdir -p ~/essy-pos-secrets && chmod 700 ~/essy-pos-secrets
keytool -genkeypair -v \
  -keystore ~/essy-pos-secrets/essy-pos-release.jks \
  -storetype PKCS12 \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -alias essy_pos_release
```

### Step 2: Configure `android/key.properties` (Git-Ignored) or Environment Variables
Create `essy_pos_flutter/android/key.properties` (never commit):
```properties
storeFile=/absolute/path/to/essy-pos-secrets/essy-pos-release.jks
keyAlias=essy_pos_release
storePassword=<STRONG_STORE_PASSWORD>
keyPassword=<STRONG_KEY_PASSWORD>
```
Or inject `ESSY_KEYSTORE_PATH`, `ESSY_KEY_ALIAS`, `ESSY_STORE_PASSWORD`, and `ESSY_KEY_PASSWORD` in CI/CD environment variables.

### Step 3: Wire `android/app/build.gradle`
Load `key.properties` (or env vars) in `android/app/build.gradle` and fail the release build if credentials are missing rather than silently falling back to `signingConfigs.debug`.

### Step 4: Verify Signed APK & Certificate Fingerprints
```bash
flutter build apk --release --split-per-abi
apksigner verify --verbose --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```
Confirm the signer DN is your organization (NOT `CN=Android Debug`) and record the SHA-256 fingerprint securely.

---

## 4. Keystore Backup & Upgrade Compatibility Warning

- **Why losing the keystore is critical:** Android enforces certificate continuity on app updates. If the release keystore is lost (outside Google Play App Signing), you **cannot** publish normal in-place updates for `lk.essypos.essy_pos_flutter`; every shop would have to back up data, uninstall the app, reinstall, and restore.
- **Backup policy:** Store encrypted copies of the `.jks` file and passwords in at least two independent offline locations (e.g., encrypted password manager + offline encrypted USB drive in a safe).
- **Migrating the pilot phone from debug-signed to production-signed:**
  1. Create and verify an **encrypted v2 local backup** on the Galaxy A32 and copy it off-device.
  2. Uninstall the debug-signed pilot APK.
  3. Install the production-signed APK.
  4. Complete initial setup / restore the verified encrypted v2 backup and confirm shop records match.
