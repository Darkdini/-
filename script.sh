#!/data/data/com.termux/files/usr/bin/bash

OUTPUT="wifi_keys.txt"
> "$OUTPUT"

banner() {
    echo " - - - Script by D1YORHAY (Termux) - - -"
}

# Check root
if ! su -c "echo ok" > /dev/null 2>&1; then
    echo "[!] Root access required. Please run Termux with root permissions."
    exit 1
fi

# Android 10+ stores configs in WifiConfigStore.xml
STORE_XML="/data/misc/wifi/WifiConfigStore.xml"
# Older Android uses wpa_supplicant.conf
WPA_CONF="/data/misc/wifi/wpa_supplicant.conf"

parse_xml() {
    local ssid="" psk=""
    while IFS= read -r line; do
        if echo "$line" | grep -q 'SSID name='; then
            ssid=$(echo "$line" | sed 's/.*SSID name="&quot;\(.*\)&quot;".*/\1/' 2>/dev/null)
            # fallback for plain value
            if [ "$ssid" = "$line" ]; then
                ssid=$(echo "$line" | grep -oP '(?<=SSID name=")[^"]+' | sed 's/^&quot;//;s/&quot;$//')
            fi
        fi
        if echo "$line" | grep -q 'PreSharedKey'; then
            psk=$(echo "$line" | grep -oP '(?<=PreSharedKey>)[^<]+')
            [ -z "$psk" ] && psk=$(echo "$line" | grep -oP '(?<=PreSharedKey value=")[^"]+')
        fi
        if echo "$line" | grep -q '</NetworkStatus>' || echo "$line" | grep -q '</WifiConfiguration>'; then
            if [ -n "$ssid" ]; then
                {
                    echo "Network : $ssid"
                    if [ -n "$psk" ]; then
                        echo "Password: $psk"
                    else
                        echo "Password: (open or not stored)"
                    fi
                    banner
                    echo ""
                } | tee -a "$OUTPUT"
            fi
            ssid=""; psk=""
        fi
    done
}

parse_wpa() {
    local ssid="" psk=""
    while IFS= read -r line; do
        case "$line" in
            *ssid=*)
                ssid=$(echo "$line" | cut -d= -f2- | tr -d '"') ;;
            *psk=*)
                psk=$(echo "$line" | cut -d= -f2- | tr -d '"') ;;
            "}")
                if [ -n "$ssid" ]; then
                    {
                        echo "Network : $ssid"
                        if [ -n "$psk" ]; then
                            echo "Password: $psk"
                        else
                            echo "Password: (open or not stored)"
                        fi
                        banner
                        echo ""
                    } | tee -a "$OUTPUT"
                fi
                ssid=""; psk="" ;;
        esac
    done
}

if su -c "[ -f '$STORE_XML' ]" 2>/dev/null; then
    echo "[*] Reading from WifiConfigStore.xml (Android 10+)..."
    su -c "cat '$STORE_XML'" 2>/dev/null | parse_xml
elif su -c "[ -f '$WPA_CONF' ]" 2>/dev/null; then
    echo "[*] Reading from wpa_supplicant.conf (Android 9 and below)..."
    su -c "cat '$WPA_CONF'" 2>/dev/null | parse_wpa
else
    echo "[!] No Wi-Fi config file found. Your Android version may store configs elsewhere."
    exit 1
fi

echo "[+] Done. Results saved to $OUTPUT"
