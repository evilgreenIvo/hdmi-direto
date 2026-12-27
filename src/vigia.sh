#!/system/bin/sh
# Espera o cabo entrar e liga a tela externa sem o usuário confirmar.
# As variáveis com ${X:-...} só mudam nos testes.
MODDIR=${0%/*}
PASTA=${PASTA:-/data/adb/hdmidireto}
PORTAS=${PORTAS:-/sys/class/drm/card*-DP-*/status /sys/class/drm/card*-HDMI*/status}
TIPO=${TIPO:-EXTERNAL}
LOG=$PASTA/registro.txt
TODAS=android.hardware.display.category.ALL_INCLUDING_DISABLED
SDK=$(getprop ro.build.version.sdk)

mkdir -p "$PASTA"
anota() { echo "$(date '+%d/%m %H:%M:%S') $*" >> "$LOG"; }

# Pausa sem abrir processo novo: lê de um cano onde nunca chega nada
CANO=$PASTA/.cano
rm -f "$CANO"; mkfifo "$CANO" && exec 9<>"$CANO"
pausa() { read -t "$1" -u9 _ 2>/dev/null; }

until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
[ -f "$LOG" ] && tail -n 80 "$LOG" > "$LOG.novo" && mv "$LOG.novo" "$LOG"
anota "ligado: $(getprop ro.product.model), Android $(getprop ro.build.version.release) ($SDK), $(getprop ro.build.type)"

# Caminho 1: chave do próprio Android, só obedecida em ROM userdebug/eng.
# Vale só até reiniciar, então some junto com o módulo.
if [ -z "$TESTE" ]; then
  for r in resetprop /data/adb/ksu/bin/resetprop /data/adb/ap/bin/resetprop /data/adb/magisk/resetprop; do
    command -v "$r" >/dev/null 2>&1 && "$r" -n persist.sys.display.enable_on_connect.external true && break
  done
fi

# Android 16+ pode abrir uma área de trabalho separada; pede a mesma imagem do celular
espelhar() {
  [ -n "$TESTE" ] || [ "$SDK" -lt 36 ] && return
  atual=$(settings get secure mirror_built_in_display)
  [ -f "$PASTA/espelho_antes" ] || echo "$atual" > "$PASTA/espelho_antes"
  [ "$atual" = 1 ] || settings put secure mirror_built_in_display 1
}
espelhar

# Caminho 2: aceita o pedido no lugar do usuário
ligadas() { cmd display get-displays -i -t "$TIPO" 2>/dev/null; }
conectadas() { cmd display get-displays -i -c "$TODAS" -t "$TIPO" 2>/dev/null; }
# A resposta passa por $( ): apontar o cmd direto pro arquivo em /data/adb faz o
# SELinux barrar o system_server, e a tela não liga ("Failed transaction").
liga() {
  resp=$(cmd display enable-display "$1" 2>&1)
  [ -n "$resp" ] && [ "$resp" != "$ultima" ] && { ultima=$resp; anota "resposta do Android: $resp"; }
}
aceita() {
  ultima=
  espelhar
  n=0
  while [ $n -lt 80 ]; do
    ids=$(conectadas)
    case "$ids" in
      *[!0-9[:space:]]*) anota "este Android não tem o comando de listar telas: $ids"; return ;;
      ?*)
        acesas=" $(echo $(ligadas)) "
        falta=
        for id in $ids; do
          case "$acesas" in *" $id "*) ;; *) falta=1; liga "$id" ;; esac
        done
        [ -z "$falta" ] && { anota "tela externa com imagem (id $(echo $ids), tentativa $n)"; return; } ;;
    esac
    n=$((n + 1)); pausa 0.1
  done
  anota "cabo entrou mas a tela não ligou (telas: $(echo $ids))"
}

desativado() { [ -e "$MODDIR/disable" ] || [ -e "$MODDIR/remove" ]; }

tem_cabo() {
  for p in $PORTAS; do
    [ -r "$p" ] || continue
    read -r s < "$p"
    [ "$s" = connected ] && return 0
  done
  return 1
}
achou=
for p in $PORTAS; do [ -r "$p" ] && achou=1; done
if [ -n "$achou" ]; then
  RITMO=0.3
else
  # Aparelho que não mostra a porta: pergunta ao Android, mais devagar
  RITMO=1.5
  tem_cabo() { [ -n "$(conectadas)" ]; }
  anota "porta de vídeo não encontrada, usando a lista de telas"
fi

antes=0
while :; do
  if tem_cabo; then
    [ $antes = 0 ] && { antes=1; desativado || { anota "cabo entrou"; aceita; }; }
  else
    [ $antes = 1 ] && { antes=0; anota "cabo saiu"; }
  fi
  pausa $RITMO
done
