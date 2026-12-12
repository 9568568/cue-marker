#!/bin/bash
# 手动构建 APK（不用 Gradle）：aapt2 + javac + d8 + zipalign + apksigner
# 需要：JDK 17+、Android SDK（platforms;android-34、build-tools;35.0.0）
# 环境变量：
#   JAVA_HOME       JDK 路径（默认用系统 java）
#   ANDROID_SDK     SDK 路径（默认 ~/Android/Sdk）
#   KEYSTORE_PASS   签名密码（必填；首次构建自动生成 cue-marker.keystore，请妥善保管）
set -e
cd "$(dirname "$0")"
if [ -n "$JAVA_HOME" ]; then export PATH="$JAVA_HOME/bin:$PATH"; fi
SDK="${ANDROID_SDK:-$HOME/Android/Sdk}"
BT="$SDK/build-tools/35.0.0"
AJAR="$SDK/platforms/android-34/android.jar"
if [ -z "$KEYSTORE_PASS" ]; then echo "请先设置 KEYSTORE_PASS 环境变量"; exit 1; fi
rm -rf build dist && mkdir -p build/res build/classes build/dex dist
"$BT/aapt2" compile --dir app/src/main/res -o build/res.zip
"$BT/aapt2" link -o build/app-unsigned.apk -I "$AJAR" --manifest app/src/main/AndroidManifest.xml -A app/src/main/assets build/res.zip
javac -source 8 -target 8 -bootclasspath "$AJAR" -cp "$AJAR" -d build/classes app/src/main/java/com/hass/cuemarker/MainActivity.java
"$BT/d8" --min-api 26 --lib "$AJAR" --output build/dex build/classes/com/hass/cuemarker/*.class
(cd build && zip -q app-unsigned.apk -j dex/classes.dex)
"$BT/zipalign" -f 4 build/app-unsigned.apk build/app-aligned.apk
if [ ! -f cue-marker.keystore ]; then
  keytool -genkeypair -keystore cue-marker.keystore -alias cuemarker -keyalg RSA -keysize 2048 -validity 10000 -storepass "$KEYSTORE_PASS" -keypass "$KEYSTORE_PASS" -dname "CN=hass, O=personal, C=CN"
fi
"$BT/apksigner" sign --ks cue-marker.keystore --ks-pass "pass:$KEYSTORE_PASS" --key-pass "pass:$KEYSTORE_PASS" --out dist/cue-marker.apk build/app-aligned.apk
echo "BUILD_OK dist/cue-marker.apk"
