# LM Light Staging (Vite Edition)

配布用スクリプトの上流。CIでビルドしたバイナリをdist_viteのGitHub Releasesから取得してテストします。
確認OK後、下の「本番昇格」の2段階でR2に反映します。

## フロー

```
CI (x*タグ) → dist_vite GitHub Releases
  ↓ stagingテスト (ここのスクリプト)
  ↓ 確認OK
staging-vite/promote.sh → dist_vite/scripts
dist_vite/promote.sh → R2 CDN (本番)
```

## URL構成

| | staging (ここ) | dist_vite (本番) |
|---|---|---|
| バイナリ | dist_vite GitHub Releases | R2 CDN |
| スクリプト | staging-vite raw (ここ) | R2 CDN (`vite-scripts/`) |

## インストール (staging)

### macOS

```bash
curl -fsSL https://raw.githubusercontent.com/lmlight-app/staging-vite/main/scripts/install-macos.sh | bash
```

### Linux

```bash
curl -fsSL https://raw.githubusercontent.com/lmlight-app/staging-vite/main/scripts/install-linux.sh | bash
```

### Windows

```powershell
irm https://raw.githubusercontent.com/lmlight-app/staging-vite/main/scripts/install-windows.ps1 | iex
```

PostgreSQL は、どの OS でも同梱の物を本体のフォルダに入れます。

### バージョンの指定

Linux と macOS は `--version`、Windows は環境変数 `DB_VERSION`。`26.10.124` の形 (年.月.日と枝番) か release tag `x20261012.4`。旧形式 `26.1012.4` も可。

```bash
curl -fsSL https://raw.githubusercontent.com/lmlight-app/staging-vite/main/scripts/install-linux.sh | bash -s -- --version 26.10.124
```

入っているバージョンより古いものも入ります (下限は Linux が 26.10.120、Windows が 26.11.231。新しいバージョンで書かれたデータは読めないことがあります)。途中で失敗した時は、同じコマンドをもう一度実行します。

### 推論エンジン

インストーラーは本体だけを入れます。vLLM・SGLang・Ollama は管理画面 > 登録管理 > 推論エンジンか `db engine install <engine>` で入れます。`install-linux-vllm.sh` / `install-linux-sglang.sh` は、既存の機のための互換 (`install-linux.sh --engine vllm` / `--engine sglang`) です。

### Docker (vLLM も動かす時は `| bash -s -- --platform cuda`)

```bash
curl -fsSL https://raw.githubusercontent.com/lmlight-app/staging-vite/main/scripts/install-docker.sh | bash
```

## 本番 curl コマンド (dist_vite → R2)

```bash
# macOS
curl -fsSL https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-scripts/install-macos.sh | bash

# Linux
curl -fsSL https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-scripts/install-linux.sh | bash

# Windows
irm https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-scripts/install-windows.ps1 | iex

# Docker (vLLM も動かす時は | bash -s -- --platform cuda)
curl -fsSL https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-scripts/install-docker.sh | bash
```

## 本番昇格 (2段階)

```bash
# ① staging の script 編集を dist_vite/scripts へ反映
#    (コピー + URL書換: staging-vite→dist_vite raw, git→R2)
cd /Users/yimai/localenv/staging-vite && ./promote.sh

# ② dist_vite を確認・commit したら、binary + scripts + README を R2 へ配信
cd /Users/yimai/localenv/dist_vite && ./promote.sh
```

> script を直した時は ① が必須（抜くと古い dist scripts が R2 に上がる）。
> binary だけの更新（新タグ）なら ② だけでよい。

使わなくなったスクリプトは `_archive/` に置きます。① は `dist_vite/scripts` に残った分を消さず、[WARN] で知らせます。
