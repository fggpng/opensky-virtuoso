#!/usr/bin/env bash
# Firma la app con la cuenta de Apple Developer y la sube a TestFlight.
# Uso: ios/scripts/testflight.sh <N> <compilación>   →  versión 1.0.N, CFBundleVersion <compilación>
# Necesita los secretos de GitHub APPLE_TEAM_ID, ASC_KEY_ID, ASC_ISSUER_ID y ASC_KEY_P8 (clave de la
# API de App Store Connect con rol Admin: crea los certificados y perfiles y firma en la nube).
set -euo pipefail
N=${1:?Falta el número de versión}
BUILD=${2:?Falta el número de compilación}
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"

for v in APPLE_TEAM_ID ASC_KEY_ID ASC_ISSUER_ID ASC_KEY_P8; do
  if [ -z "${!v:-}" ]; then echo "::error::Falta el secreto $v (Settings → Secrets and variables → Actions)."; exit 1; fi
done

WORK=$(mktemp -d)
KEYCHAIN="$WORK/firma.keychain-db"
cleanup() {
  security delete-keychain "$KEYCHAIN" >/dev/null 2>&1 || true
  rm -rf "$WORK"
}
trap cleanup EXIT

KEY="$WORK/AuthKey_${ASC_KEY_ID}.p8"
printf '%s\n' "$ASC_KEY_P8" > "$KEY"
AUTH=(-allowProvisioningUpdates
      -authenticationKeyPath "$KEY"
      -authenticationKeyID "$ASC_KEY_ID"
      -authenticationKeyIssuerID "$ASC_ISSUER_ID")

# Llavero temporal y desbloqueado: ahí guarda Xcode el certificado de desarrollo que crea.
security create-keychain -p "" "$KEYCHAIN"
security set-keychain-settings -lut 21600 "$KEYCHAIN"
security unlock-keychain -p "" "$KEYCHAIN"
security list-keychains -d user -s "$KEYCHAIN" $(security list-keychains -d user | tr -d '"')
security default-keychain -d user -s "$KEYCHAIN"

echo "== Núcleo Kotlin: framework para iOS"
./gradlew --no-daemon --stacktrace -Popensky.skipAndroid=true :core:assembleOpenSkyCoreReleaseXCFramework

echo "== Proyecto de Xcode (XcodeGen)"
command -v xcodegen >/dev/null || brew install xcodegen
(cd ios && xcodegen generate)

echo "== Archivo firmado: versión 1.0.$N ($BUILD)"
mkdir -p build
SIGN=(MARKETING_VERSION="1.0.$N"
      CURRENT_PROJECT_VERSION="$BUILD"
      DEVELOPMENT_TEAM="$APPLE_TEAM_ID"
      CODE_SIGN_STYLE=Automatic
      CODE_SIGN_IDENTITY="Apple Development")
set +e
xcodebuild archive \
  -project ios/OpenSky.xcodeproj \
  -scheme OpenSky \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build/ios \
  -archivePath build/OpenSky.xcarchive \
  "${AUTH[@]}" "${SIGN[@]}" > build/archive.log 2>&1
STATUS=$?
set -e
grep -E "error:|ARCHIVE (SUCCEEDED|FAILED)|\*\* " build/archive.log | head -60 || true
[ $STATUS -eq 0 ] || { echo "::error::Falló el archivo firmado"; tail -60 build/archive.log; exit 1; }

echo "== Exportar y subir a App Store Connect (TestFlight)"
cat > "$WORK/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>upload</string>
  <key>teamID</key><string>${APPLE_TEAM_ID}</string>
  <key>signingStyle</key><string>automatic</string>
  <key>uploadSymbols</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
  <key>testFlightInternalTestingOnly</key><true/>
</dict>
</plist>
PLIST
set +e
xcodebuild -exportArchive \
  -archivePath build/OpenSky.xcarchive \
  -exportOptionsPlist "$WORK/ExportOptions.plist" \
  -exportPath build/export \
  "${AUTH[@]}" > build/export.log 2>&1
STATUS=$?
set -e
grep -E "error|Upload|upload|EXPORT (SUCCEEDED|FAILED)|\*\* " build/export.log | head -60 || true
[ $STATUS -eq 0 ] || { echo "::error::Falló la subida a TestFlight"; tail -80 build/export.log; exit 1; }
echo "== Subida 1.0.$N ($BUILD). Aparece en App Store Connect › TestFlight cuando Apple termina de procesarla."
