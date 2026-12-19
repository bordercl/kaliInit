#!/usr/bin/env zsh
# 設定先: ~/.zshrc
# - ~/bin と ~/go/bin をPATHに追加
# - 端末操作を ~/Logs/ に自動保存
# - 指定したPythonツールの警告を非表示

set -euo pipefail

# 実行時にASCIIアートを表示する
cat <<'EOF'
              __                        __      __  _____ __
   ________  / /___  ______        ____/ /___  / /_/ __(_) /__  _____
  / ___/ _ \/ __/ / / / __ \______/ __  / __ \/ __/ /_/ / / _ \/ ___/
 (__  )  __/ /_/ /_/ / /_/ /_____/ /_/ / /_/ / /_/ __/ / /  __(__  )
/____/\___/\__/\__,_/ .___/      \__,_/\____/\__/_/ /_/_/\___/____/
                   /_/
EOF

# 警告を非表示にするPythonツールを指定します。
# 追加形式: コマンド名:/実行ファイルの絶対パス
PYTHON_WARNING_TOOLS=(
    'dirsearch:/usr/bin/dirsearch'
)

setup_path() {
    local zshrc="$1"
    # 既存のログ設定より前にPATH設定を挿入します。
    python3 - "$zshrc" <<'PYTHON'
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
header = "# ===== PATH設定 ====="
if header in text.splitlines():
    print("[*] PATH settings already exist; skipped.")
    sys.exit(0)

block = r'''# ===== PATH設定 =====
# 自作ツールを優先して検索する
case ":$PATH:" in
    *:"$HOME/bin":*) ;;
    *) export PATH="$HOME/bin:$PATH" ;;
esac

# kerbruteなどのGo製ツールを置く場所を検索対象に追加する
case ":$PATH:" in
    *:"$HOME/go/bin":*) ;;
    *) export PATH="$PATH:$HOME/go/bin" ;;
esac

'''
markers = ("# ===== 端末の自動ログ保存 =====", "# ===== Terminal Auto Logging =====")
positions = [text.find(m) for m in markers if m in text]
if positions:
    i = min(positions)
    text = text[:i] + block + text[i:]
else:
    if text and not text.endswith("\n"):
        text += "\n"
    text += "\n" + block
path.write_text(text, encoding="utf-8")
print("[+] Added PATH settings.")
PYTHON
}

setup_terminal_logging() {
    local zshrc="$1"
    if grep -Fqx '# ===== Terminal Auto Logging =====' "$zshrc" ||
       grep -Fqx '# ===== 端末の自動ログ保存 =====' "$zshrc"; then
        echo '[*] Terminal auto logging already exists; skipped.'
        return
    fi

    cat >> "$zshrc" <<'EOF'

# ===== 端末の自動ログ保存 =====
if [[ -o interactive && -z "${TERMINAL_LOGGING:-}" ]]; then
    export TERMINAL_LOGGING=1
    LOG_DIR="$HOME/Logs"
    mkdir -p "$LOG_DIR"
    chmod 700 "$LOG_DIR"
    LOG_FILE="$LOG_DIR/$(date +%Y%m%d_%H%M%S)_${$}.log"
    exec script -q -f "$LOG_FILE"
fi
EOF
    echo '[+] Added terminal auto logging.'
}

setup_python_warning_tool() {
    local zshrc="$1" name="$2" executable="$3"
    if [[ ! "$name" =~ ^[a-zA-Z_][a-zA-Z0-9_-]*$ || ! "$executable" =~ ^/[a-zA-Z0-9_./-]+$ ]]; then
        printf '[!] Invalid tool name or executable path: %s %s\n' "$name" "$executable" >&2
        return 1
    fi
    if grep -Eq "^[[:space:]]*(function[[:space:]]+${name}([[:space:]]|\\(|\\{)|${name}[[:space:]]*\\(\\))" "$zshrc"; then
        printf '[*] %s function already exists; skipped.\n' "$name"
        return
    fi
    {
        printf '\n# %s のPython警告を非表示にする\n' "$name"
        printf '%s() {\n' "$name"
        printf '    PYTHONWARNINGS="ignore::DeprecationWarning,ignore::SyntaxWarning" \\\n'
        printf '        %s "$@"\n' "$executable"
        printf '}\n'
    } >> "$zshrc"
    printf '[+] Added warning settings for %s.\n' "$name"
}

setup_zshrc() {
    local zshrc="$HOME/.zshrc" entry name executable
    touch "$zshrc"
    setup_path "$zshrc"
    setup_terminal_logging "$zshrc"
    for entry in "${PYTHON_WARNING_TOOLS[@]}"; do
        name="${entry%%:*}"
        executable="${entry#*:}"
        setup_python_warning_tool "$zshrc" "$name" "$executable"
    done
}

# 他のドットファイル用の設定関数は、必要に応じてここに追加します。
main() {
    setup_zshrc
}

main "$@"
echo '[+] Open a new terminal to apply the settings.'
