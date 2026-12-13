#!/system/bin/sh
# Samsung starts USB as charging only (sec_charging,adb) on every boot. Switch to
# file transfer once the system is up. Runs as the shell user. Switch only once:
# a second switch right after the first leaves adb offline on the PC.
sleep 15
case "$(getprop sys.usb.config)" in
    sec_charging*) svc usb setFunctions mtp ;;
esac
