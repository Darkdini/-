<h1 align="center">WiFi Password Receiver — Termux</h1>

<p align="center">Bash-скрипт для Termux (Android) — извлекает сохранённые пароли Wi-Fi из системных файлов и записывает их в <code>wifi_keys.txt</code>.</p>

## Требования

- Termux ([F-Droid](https://f-droid.org/packages/com.termux/))
- Root-доступ на устройстве

## Установка

```bash
git clone https://github.com/dyrhyrv/wfpe/
cd wfpe
chmod +x script.sh
```

## Использование

```bash
./script.sh
```

Результат сохраняется в файл `wifi_keys.txt` в текущей директории.

## Как это работает

1. Проверяет наличие root-доступа через `su`.
2. На **Android 10+** читает `/data/misc/wifi/WifiConfigStore.xml`.
3. На **Android 9 и ниже** читает `/data/misc/wifi/wpa_supplicant.conf`.
4. Парсит SSID и пароли (PSK), записывает в `wifi_keys.txt`.

## Авторы

- [dyrhyrv](https://github.com/dyrhyrv)

## Лицензия

[MIT](https://github.com/dyrhyrv/wfpe/blob/main/LICENSE)

## Отказ от ответственности

Скрипт предоставляется исключительно в образовательных целях. Используйте только в сетях, на доступ к которым у вас есть явное разрешение. Автор не несёт ответственности за неправомерное использование.
