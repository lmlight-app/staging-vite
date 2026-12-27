#!/bin/bash
set -e

INSTALL_DIR="${DB_INSTALL_DIR:-$(sed -n 's/^WorkingDirectory=//p' /etc/systemd/system/db.service 2>/dev/null | head -1)}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/db}"

if [ "$(uname -s)" != "Linux" ] || [ "$(uname -m)" != "x86_64" ]; then
    echo "[ERROR] OpenVINO は Linux の Intel 機 (x86_64) のみです"
    exit 1
fi
if [ ! -x "${INSTALL_DIR}/api" ]; then
    echo "[ERROR] DigitalBase が見つかりません: ${INSTALL_DIR} (場所が違う時は DB_INSTALL_DIR を指定してください)"
    exit 1
fi
if ! "${INSTALL_DIR}/api" engine install --help 2>/dev/null | grep -q openvino; then
    echo "[ERROR] この版の DigitalBase は OpenVINO に対応していません。先にアップデートしてください"
    exit 1
fi

OWNER="$(stat -c %U "${INSTALL_DIR}/api")"
cd "$INSTALL_DIR"
if [ "$(id -un)" = "$OWNER" ]; then
    ./api engine install openvino "$@"
else
    sudo -H -u "$OWNER" ./api engine install openvino "$@"
fi

echo "   使うには .env に LLM_BACKEND=openvino と ENGINE_CHAT_MODEL (例: OpenVINO/Qwen3.5-4B-int4-ov) を書いて DigitalBase を再起動します"
