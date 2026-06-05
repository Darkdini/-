#!/data/data/com.termux/files/usr/bin/bash
#
# portscan.sh — сканирование портов в локальной Wi-Fi сети из Termux.
# Root НЕ требуется (используется TCP connect-скан).
#
# Зависимости: pkg install nmap iproute2
#

OUTPUT="open_ports.txt"

# --- Проверка nmap ---
if ! command -v nmap > /dev/null 2>&1; then
    echo "[!] nmap не установлен. Установи его:"
    echo "    pkg install nmap"
    exit 1
fi

# --- Определяем локальную подсеть ---
# Берём IP и маску активного интерфейса (обычно wlan0).
CIDR=$(ip -o -f inet addr show 2>/dev/null \
    | awk '!/127\.0\.0\.1/ {print $4}' \
    | head -n1)

if [ -z "$CIDR" ]; then
    echo "[!] Не удалось определить подсеть автоматически."
    read -p "    Введи диапазон вручную (например 192.168.1.0/24): " CIDR
fi

if [ -z "$CIDR" ]; then
    echo "[!] Подсеть не задана. Выход."
    exit 1
fi

echo "[*] Локальная сеть: $CIDR"
echo "[*] Этап 1/2 — поиск активных устройств..."

# ICMP ping без root на Android не работает.
# Используем TCP-ping на порты 80 и 443 для обнаружения хостов.
HOSTS=$(nmap -sn -PS80,443 -PU53 --unprivileged "$CIDR" -oG - 2>/dev/null \
    | awk '/Up$/{print $2}')

# Фолбэк: если TCP-ping тоже ничего не нашёл — сканируем всю подсеть напрямую
if [ -z "$HOSTS" ]; then
    echo "[!] Ping-скан не нашёл устройств — пробую прямой скан подсети (-Pn)..."
    HOSTS=$(nmap -sT -Pn -F --open "$CIDR" -oG - 2>/dev/null \
        | awk '/open/{print $2}' | sort -u)
fi

if [ -z "$HOSTS" ]; then
    echo "[!] Активные устройства не найдены."
    echo "    Проверь, что Wi-Fi подключён, и попробуй ввести подсеть вручную."
    exit 1
fi

echo "[+] Найдено устройств:"
echo "$HOSTS" | sed 's/^/      /'
echo ""

# --- Сканирование портов на каждом хосте ---
echo "[*] Этап 2/2 — сканирование открытых портов..."
> "$OUTPUT"

for ip in $HOSTS; do
    echo "---------------------------------------------"
    echo "[>] Хост: $ip"
    {
        echo "============================================="
        echo "Host: $ip"
    } >> "$OUTPUT"

    # -sT        : TCP connect (без root)
    # -Pn        : не пинговать, сразу сканировать (нужно без root)
    # -F         : 100 популярных портов (убери для всех 1000)
    # -sV        : версия сервиса
    nmap -sT -Pn -F -sV "$ip" 2>/dev/null \
        | tee -a "$OUTPUT" \
        | grep -E '^[0-9]+/(tcp|udp)' \
        | sed 's/^/      /'
    echo "" >> "$OUTPUT"
done

echo "---------------------------------------------"
echo "[+] Готово. Подробный отчёт сохранён в $OUTPUT"
