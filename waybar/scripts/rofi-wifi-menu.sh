#!/bin/bash
# Wi-Fi picker: list, select, prompt for password if needed, connect.
# Builds the profile explicitly with wpa-psk because `nmcli dev wifi connect`
# fails here with "802-11-wireless-security.key-mgmt: property is missing".

if [[ $(nmcli -g WIFI g) == disabled ]]; then
	[[ $(printf 'Enable Wi-Fi\n' | rofi -dmenu -p "Wi-Fi off") ]] && nmcli radio wifi on && sleep 2
	exit
fi

nmcli dev wifi rescan 2>/dev/null
# -t escapes ':' in values as '\:'; SSIDs with ':' are a known gap (shown mangled).
mapfile -t rows < <(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list | awk -F: '$4 != "" && !seen[$4]++')

menu=("󰖪  Disable Wi-Fi")
ssids=("")
for r in "${rows[@]}"; do
	IFS=: read -r use sig sec ssid <<<"$r"
	lock=" "; [[ -n $sec && $sec != -- ]] && lock="󰌾"
	mark=" "; [[ $use == '*' ]] && mark="●"
	menu+=("$mark $lock $sig%  $ssid")
	ssids+=("$ssid")
done

idx=$(printf '%s\n' "${menu[@]}" | rofi -dmenu -no-custom -i -format i -p "Wi-Fi")
[[ -z $idx ]] && exit
if [[ $idx == 0 ]]; then nmcli radio wifi off; exit; fi

ssid=${ssids[$idx]}
sec=$(awk -F: -v s="$ssid" '$4==s{print $3; exit}' <<<"$(printf '%s\n' "${rows[@]}")")
ok() { notify-send "Wi-Fi" "Connected to \"$ssid\""; }
fail() { notify-send -u critical "Wi-Fi" "Failed to connect to \"$ssid\""; }

# Saved profile: just bring it up.
if nmcli -g NAME connection show | grep -qxF -- "$ssid"; then
	nmcli connection up id "$ssid" &>/dev/null && ok || fail
	exit
fi

security=()
activation=()
pw=
if [[ -n $sec && $sec != -- ]]; then
    pw=$(rofi -dmenu -password -p "Password for $ssid" </dev/null)
    [[ -n $pw ]] || exit 0
    security=(wifi-sec.key-mgmt wpa-psk)
    activation=(passwd-file /dev/stdin)
fi

nmcli connection add type wifi con-name "$ssid" ssid "$ssid" "${security[@]}" &>/dev/null || { fail; exit 1; }
# Keep the passphrase out of process arguments and temporary files.
if printf '802-11-wireless-security.psk:%s\n' "$pw" | nmcli connection up id "$ssid" "${activation[@]}" &>/dev/null; then
    ok
else
    nmcli connection delete id "$ssid" &>/dev/null
    fail
fi
