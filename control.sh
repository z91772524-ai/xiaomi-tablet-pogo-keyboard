#!/system/bin/sh
[ "$(getprop ro.product.device)" = nabu ] || { echo "此模块只适用于 nabu。"; exit 1; }
mode=$1
config=/data/adb/pad5-pogo-no-autostart
case "$mode" in
    auto-on)
        rm -f "$config" || exit 1
        echo "开机自动启用：开启"
        exit 0
        ;;
    auto-off)
        (umask 077; : > "$config") || exit 1
        echo "开机自动启用：关闭"
        exit 0
        ;;
    status)
        if [ -f "$config" ]; then echo "开机自动启用：关闭"; else echo "开机自动启用：开启"; fi
        if grep -q '^N: Name="Xiaomi Pad"$' /proc/bus/input/devices; then
            echo "当前已识别磁吸键盘。"
        else
            echo "当前未识别磁吸键盘。"
        fi
        exit 0
        ;;
    boot)
        if [ -f "$config" ]; then
            echo "开机自动启用：关闭。保留当前键盘状态。"
            exit 0
        fi
        mode=on
        ;;
esac
node=/sys/bus/platform/devices/soc:xiaomi_keyboard/xiaomi_keyboard_conn_status
state=/dev/.pad5-pogo-state
for attempt in 1 2 3 4 5 6 7 8 9 10; do
    [ -w "$node" ] && break
    sleep 1
done
[ -w "$node" ] || { echo "找不到可写的键盘驱动接口。"; exit 1; }
keyboard_detected() {
    grep -q '^N: Name="Xiaomi Pad"$' /proc/bus/input/devices
}
if [ "$mode" = toggle ]; then
    case "$(cat "$state" 2>/dev/null)" in
        on) mode=off ;;
        off) mode=on ;;
        *) if keyboard_detected; then mode=off; else mode=on; fi ;;
    esac
fi
case "$mode" in
    on) command=enable_keyboard; label=开启 ;;
    off) command=disable_keyboard; label=关闭 ;;
    *) exit 1 ;;
esac
printf '%s\n' "$command" > "$node" || exit 1
printf '%s\n' "$mode" > "$state" || exit 1
printf '已向驱动发送%s指令。\n' "$label"
for attempt in 1 2 3; do
    if keyboard_detected; then actual=on; else actual=off; fi
    [ "$actual" = "$mode" ] && break
    sleep 1
done
if [ "$actual" = on ]; then
    echo "系统已识别到小米键盘。"
else
    echo "系统当前未枚举到小米键盘。"
fi
if [ -f "$config" ]; then echo "开机自动启用：关闭"; else echo "开机自动启用：开启"; fi
