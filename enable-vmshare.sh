#!/usr/bin/env zsh
set -euo pipefail

# 追加したい共有フォルダの設定を記載します。
entries=(
  '.host:/oscp /home/kali/oscp fuse.vmhgfs-fuse allow_other,uid=1000,gid=1000,umask=022 0 0'
  '.host:/htb /home/kali/htb fuse.vmhgfs-fuse allow_other,uid=1000,gid=1000,umask=022 0 0'
)

# /etc/fstabへの書き込みにはroot権限が必要です。
if (( EUID != 0 )); then
  print -u2 'sudo を付けて実行してください。'
  exit 1
fi

# マウント先のディレクトリを作成します。
for entry in "${entries[@]}"; do
  fields=(${=entry})
  mkdir -p -- "${fields[2]}"
  print "マウント先を確認しました: ${fields[2]}"
done

# 同じ行がなければ追加します。
for entry in "${entries[@]}"; do
  if grep -Fxq -- "$entry" /etc/fstab; then
    print "設定済み: $entry"
  else
    # ファイルの末尾に改行がない場合だけ改行を補います。
    if [[ -s /etc/fstab && -n "$(tail -c 1 /etc/fstab)" ]]; then
      printf '\n' >> /etc/fstab
    fi
    printf '%s\n' "$entry" >> /etc/fstab
    print "追加しました: $entry"
  fi
done

# systemdに設定を再読み込みさせ、fstabに従ってマウントします。
print 'systemdの設定を再読み込みします。'
systemctl daemon-reload
print 'fstabに従ってマウントします。'
mount -a
print 'マウント処理が完了しました。'
