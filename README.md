# kaliInit

## 使い方

* curl を使用する場合
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/setup-kali.sh | zsh
```

* wget を使用する場合
```sh
wget -qO- https://raw.githubusercontent.com/bordercl/kaliInit/main/setup-kali.sh | zsh
```

⸻

## コマンド一覧

📦 パッケージ一括インストール
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/install-packages.sh | zsh
```

🧑‍💻 Visual Studio Code インストール
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/install-vscode.sh | zsh
```

🧩 Firefox アドオン追加
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/add-firefox-extensions.zsh | zsh
```

🌐 Firefox about:config 設定
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/setup-firefox-aboutConfig.sh | zsh
```

🏠 ドットファイル設定（PATH・端末ログ・Python警告）
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/setup-dotfiles.sh | zsh
```

🖥 Terminator ショートカット設定
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/setup-terminator-shortcuts.zsh | zsh
```

🈶 日本語入力（Anthy）
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/setup-anthy-ja.sh | zsh
```

⸻

### sudo 必須

以下のスクリプトは **root 権限での実行が前提**です。  
そのため、`curl | sudo zsh` の形式で実行してください。

📂 VMware共有フォルダの自動マウント設定

`/etc/fstab` に設定を追加し、systemdの設定再読み込みとマウントを実行します。

```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/enable-vmshare.sh | sudo zsh
```

> 初期設定は共有名 `oscp`・`htb`、マウント先 `/home/kali/oscp`・`/home/kali/htb`、UID・GID `1000` です。環境が異なる場合は、スクリプト内の設定を変更してください。

🔐 LightDM 自動ログイン有効化
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/enable-autologin.sh | sudo zsh
```

⚙️ サービス有効化
```sh
curl -sSL https://raw.githubusercontent.com/bordercl/kaliInit/main/enable-services.zsh | sudo zsh
```
