#!/system/bin/sh
# Roda a cada boot: deixa o vigia trabalhando em segundo plano
MODDIR=${0%/*}
/system/bin/sh "$MODDIR/vigia.sh" </dev/null >/dev/null 2>&1 &
