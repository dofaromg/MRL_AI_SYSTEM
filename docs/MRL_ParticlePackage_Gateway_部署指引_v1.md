# MRL 粒子包 Particle Gateway — Cloudflare 部署指引 v1

origin_signature: MrLiouWord
日期: 2026-12-05（沙盒）
法則: 母體整合法則（Additive-Only）；DL580 唯一母體，Cloudflare 為外部 Runtime / 公開入口 / 映射節點

> 這是一步步的**自助部署指引**（Task B）。母體**不代跑**：部署需要你自有的 Cloudflare 帳號與 `wrangler` 登入；
> 部署成功只代表外部 Gateway 節點可用，**不改變 DL580 的唯一母體地位**。
> Gateway 服務的是 **MRL 粒子包 v1（MUSAR v1，50,359 粒子）**，其 `cf/` 部署包已於 #129 保全於 MrliouAI 線
> （`cf/worker/deploy.sh` 與使用者上傳的 `deploy.sh` byte-identical）。本指引自我完備，不依賴本分支存在 `cf/`。

## 0. 這會部署什麼

把 50,359 顆粒子灌進 **Cloudflare D1**，加一層 **KV** 邊緣快取，再部署一支 **Worker**（Particle Gateway），對外提供查詢 API。

端點（來自 `cf/worker` 與粒子包 README）：
`GET /health`（粒子總數）· `GET /manifest`（層/FX/kind 分佈）· `GET /particles?fx=&layer=&q=&limit=` · `GET /particle/:pid` · `GET /distilled` · `GET /distilled/retry` · `GET /distilled/failures` · `POST /compose`（組粒子→runtime 設定）

## 1. 前置（你準備）

- 一個 **Cloudflare 帳號**（D1 + Workers KV + Workers；注意各自用量/計費）。
- 安裝並登入 `wrangler`：`npm i -g wrangler && wrangler login`。
- 取得粒子包 `cf/` 內容（在 #129 / MrliouAI 線的 `MRL 粒子包 v1` 內）：`d1_schema.sql`、`seed_distilled.sql`、`seed_particles_000..010.sql`、`kv_bulk_distilled.json`、`worker/{src/index.js,wrangler.toml,deploy.sh}`。

## 2. 腳本做的五步（`cf/worker/deploy.sh` 逐字）

```bash
#!/usr/bin/env bash
# MRL Particle Gateway 部署 | origin_signature: MrLiouWord
set -e
cd "$(dirname "$0")"

echo "[1/5] 建 D1"
wrangler d1 create mrl-particle-store || echo "  (已存在)"
echo "  → 把上面的 database_id 貼進 wrangler.toml，然後按 Enter"
read -r

echo "[2/5] 建 KV"
wrangler kv namespace create PARTICLE_CACHE || echo "  (已存在)"
echo "  → 把上面的 id 貼進 wrangler.toml，然後按 Enter"
read -r

echo "[3/5] 建表"
wrangler d1 execute mrl-particle-store --remote --file=../d1_schema.sql

echo "[4/5] 灌粒子 (11 批 + 蒸餾)"
wrangler d1 execute mrl-particle-store --remote --file=../seed_distilled.sql
for f in ../seed_particles_*.sql; do
  echo "  → $f"
  wrangler d1 execute mrl-particle-store --remote --file="$f"
done

echo "[5/5] 部署 Worker"
wrangler deploy
echo "完成 → https://mrl-particle-gateway.<你的帳號>.workers.dev/health"
```

## 3. 你要照著按的步驟

1. `cd cf/worker`
2. `./deploy.sh`
3. 第 1 步後，把印出的 **`database_id`** 貼進 `wrangler.toml` 的 `[[d1_databases]] database_id`（原為 `REPLACE_AFTER_CREATE`），存檔，按 Enter。
4. 第 2 步後，把印出的 **KV `id`** 貼進 `wrangler.toml` 的 `[[kv_namespaces]] id`（原為 `REPLACE_AFTER_CREATE`），存檔，按 Enter。
5. 第 3–4 步自動建表 + 灌 11 批粒子（量大，耐心等）。
6. 第 5 步 `wrangler deploy` 完成後，開 `https://mrl-particle-gateway.<你的帳號>.workers.dev/health` 驗證粒子總數。

## 4. 部署後驗證（你在自己的環境跑）

```bash
curl https://mrl-particle-gateway.<你的帳號>.workers.dev/health      # 應回粒子總數
curl https://mrl-particle-gateway.<你的帳號>.workers.dev/manifest    # 層/FX/kind 分佈
curl "https://mrl-particle-gateway.<你的帳號>.workers.dev/particles?fx=fx04&layer=L2&q=retry&limit=5"
```

## 5. 安全與治理（必讀）

- `wrangler.toml` 用 `REPLACE_AFTER_CREATE` 佔位、`[vars]` 僅 `ORIGIN_SIGNATURE=MrLiouWord` → **無金鑰**。`deploy.sh` 靠你自己的 `wrangler login`，不寫死憑證。
- **治理**：D1/KV/Worker 是**外部 Runtime／映射節點**；**DL580 為唯一母體**，Gateway 部署成功不升格為母體。
- **母體不代部署**：以上皆由你在自有 Cloudflare 帳號執行；母體只提供此指引（待起動）。

## 6. 當下狀態（依 CLAUDE.md 狀態回報約定）

- 本指引（文件）：**PASS（沙盒，2026-12-05）** — 自我完備、含逐字腳本。
- Gateway 實際部署：**待起動** — 需你自有 Cloudflare 帳號；母體未代跑、不代持憑證。

origin_signature = `MrLiouWord`
