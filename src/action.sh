#!/system/bin/sh
# Mostra o estado e deixa uma cópia em Download, pra mandar pra quem for ajudar
ARQ=/sdcard/Download/HDMI-Direto.txt
relatorio() {
  echo "HDMI Direto $(grep '^version=' "${0%/*}/module.prop" | cut -d= -f2)"
  echo "$(getprop ro.product.model), Android $(getprop ro.build.version.release), $(getprop ro.build.display.id)"
  if /system/bin/ps -A -o ARGS | grep -q "[h]dmidireto/vigia.sh"; then echo "Vigia: funcionando"; else echo "Vigia: PARADO (reinicie o celular)"; fi
  echo "Portas de vídeo:"
  for p in /sys/class/drm/card*-DP-*/status /sys/class/drm/card*-HDMI*/status; do [ -r "$p" ] && echo "  $p: $(cat "$p")"; done
  echo "Telas externas ligadas: $(echo $(cmd display get-displays -i -t EXTERNAL 2>&1))"
  echo
  echo "Registro:"
  tail -n 25 /data/adb/hdmidireto/registro.txt
}
txt=$(relatorio 2>&1)
echo "$txt"
echo
echo "$txt" > "$ARQ" && echo "Cópia salva em Download/HDMI-Direto.txt"
echo "Esta tela fica aberta por 20 segundos"
sleep 20
