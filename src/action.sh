#!/system/bin/sh
MODDIR=${0%/*}
if ps -A -o ARGS | grep -q "[h]dmidireto/vigia.sh"; then echo "Vigia: funcionando"; else echo "Vigia: PARADO (reinicie o celular)"; fi
echo "Portas de vídeo:"
for p in /sys/class/drm/card*-DP-*/status /sys/class/drm/card*-HDMI*/status; do [ -r "$p" ] && echo "  $p: $(cat "$p")"; done
echo "Telas externas ligadas: $(echo $(cmd display get-displays -i -t EXTERNAL 2>&1))"
echo
echo "Registro:"
tail -n 25 /data/adb/hdmidireto/registro.txt
