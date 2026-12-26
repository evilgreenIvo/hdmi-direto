ui_print "- HDMI Direto"
ui_print "- Android $(getprop ro.build.version.release), $(getprop ro.product.model)"
[ "$API" -lt 34 ] && ui_print "! Esse Android é anterior ao pedido de espelhar; o módulo não deve fazer diferença"
set_perm_recursive "$MODPATH" 0 0 0755 0644
ui_print "- Reinicie o celular e ligue o cabo"
