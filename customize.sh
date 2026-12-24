[ "$(getprop ro.product.device)" = nabu ] || abort "This module only supports Xiaomi Pad 5 (nabu)."
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/control.sh" 0 0 0755
