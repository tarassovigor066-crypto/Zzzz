#!/bin/bash
# Сборка APK без Gradle. Нужны пакеты Ubuntu:
#   apt-get install android-sdk-platform-23 aapt apksigner zipalign dalvik-exchange
# Ключ подписи (notes.keystore) менять нельзя: иначе обновление не встанет поверх
# старой версии, и придётся удалять приложение вместе с заметками.
set -e
cd "$(dirname "$0")"
SDK=/usr/lib/android-sdk/platforms/android-23/android.jar
OUT=build; rm -rf $OUT; mkdir -p $OUT/classes $OUT/assets/icons
cp ../index.html ../manifest.json $OUT/assets/
cp ../icons/*.png $OUT/assets/icons/
aapt package -f -M AndroidManifest.xml -S res -A $OUT/assets -I $SDK -F $OUT/unsigned.apk
javac -source 8 -target 8 -bootclasspath $SDK -d $OUT/classes -nowarn -Xlint:-options src/com/mynotes/app/*.java
dalvik-exchange --dex --output=$OUT/classes.dex $OUT/classes
(cd $OUT && aapt add unsigned.apk classes.dex >/dev/null)
zipalign -f 4 $OUT/unsigned.apk $OUT/aligned.apk
apksigner sign --ks notes.keystore --ks-pass pass:mynotes --key-pass pass:mynotes --out ../notes.apk $OUT/aligned.apk
apksigner verify ../notes.apk && echo "Готово: notes.apk"
