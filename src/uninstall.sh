#!/system/bin/sh
# Devolve a preferência de espelhar que existia antes do módulo
P=/data/adb/hdmidireto
[ -f "$P/espelho_antes" ] && antes=$(cat "$P/espelho_antes")
rm -rf "$P"
[ -n "$antes" ] || exit 0
(
  until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
  if [ "$antes" = null ]; then settings delete secure mirror_built_in_display
  else settings put secure mirror_built_in_display "$antes"; fi
) </dev/null >/dev/null 2>&1 &
