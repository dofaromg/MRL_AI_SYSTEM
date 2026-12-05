# MRL 粒子包 Particle Gateway — Cloudflare 部署指引 v1

origin_signature: MrLiouWord
日期: 2026-12-05（沙盒）
法則: 母體整合法則（Additive-Only）；DL580 唯一母體，Cloudflare 為外部 Runtime / 公開入口 / 映射節點

> 這是一步步的**自助部署指引**（Task B）。母體**不代跑**：部署需要你自有的 Cloudflare 帳號與 `wrangler` 登入；
> 部署成功只代表外部 Gateway 節點可用，**不改變 DL580 的唯一母體地位**。
> Gateway 服務的是 **MRL 粒子包 v1（MUSAR v1，50,359 粒子）**，其 `cf/` 部署包已於 #129 保全於 MrliouAI 線
> （`cf/worker/deploy.sh` 與使用者上傳的 `deploy.sh` byte-identical）。
>
> **誠實邊界（修正 self-contained 誇大）**：本指引逐字收錄 `deploy.sh`（§2），作為**程序說明**自我完備；
> 但**實際執行還需要 `cf/` 其餘檔案**（`d1_schema.sql`、`seed_distilled.sql`、`seed_particles_000..010.sql`、
> `kv_bulk_distilled.json`、`worker/{src/index.js,wrangler.toml}`），這些**不在本分支**，須自 #129 粒子包
> （`MrliouAI` 線的 `MRL 粒子包 v1`，路徑 `cf/`）取得並置於本機 `cf/`（見 §1）。故本指引**不假設本分支含 `cf/`**，但也**非零依賴**。

## 0. 這會部署什麼

把 50,359 顆粒子灌進 **Cloudflare D1**，加一層 **KV** 邊緣快取，再部署一支 **Worker**（Particle Gateway），對外提供查詢 API。

端點（來自 `cf/worker` 與粒子包 README）：
`GET /health`（粒子總數）· `GET /manifest`（層/FX/kind 分佈）· `GET /particles?fx=&layer=&q=&limit=` · `GET /particle/:pid` · `GET /distilled` · `GET /distilled/retry` · `GET /distilled/failures` · `POST /compose`（組粒子→runtime 設定）

## 1. 前置（你準備）

- 一個 **Cloudflare 帳號**（D1 + Workers KV + Workers；注意各自用量/計費）。
- 安裝並登入 `wrangler`：`npm i -g wrangler && wrangler login`。
- **取得並放置 `cf/`（必做，否則 §3 跑不起來）**：從 #129 粒子包取得整個 `cf/`（在 **`MrliouAI`** 分支的 `MRL 粒子包 v1`，路徑 `cf/`），包含 `d1_schema.sql`、`seed_distilled.sql`、`seed_particles_000..010.sql`、`kv_bulk_distilled.json`、`worker/{src/index.js,wrangler.toml,deploy.sh}`。放到本機工作目錄下的 `cf/`，使 `cd cf/worker` 可用。
  - 取法（任一）：`git fetch origin MrliouAI && git checkout origin/MrliouAI -- cf/`（在本 repo clone 內），或自 #129 PR 下載 `cf/` 目錄。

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

> **已存在資源的取 id（重跑／部分完成時必看）**：`deploy.sh` 對 `create` 失敗一律 `|| echo "(已存在)"`，所以若 D1／KV 已存在，它**只印「(已存在)」、不印 id**，第 3/4 步會卡住。此時自己查 id：
> - D1：`wrangler d1 list`（找 `mrl-particle-store` 的 `database_id`）
> - KV：`wrangler kv namespace list`（找 `PARTICLE_CACHE` 的 `id`）
> 把查到的 id 貼進 `wrangler.toml` 再按 Enter。**若印出的不是「已存在」而是其他錯誤（權限/額度/網路），應停止排查，不可當成已存在繼續。**

5. 第 3–4 步自動建表 + 灌 11 批粒子（量大，耐心等）。
6. 第 5 步 `wrangler deploy` 完成後，`wrangler deploy` 會**印出實際的 Worker URL**（host 是你的**帳號 subdomain**，未必等於帳號名）。用**那個印出的 URL**開 `/health` 驗證粒子總數，不要自行用帳號名拼湊。

## 4. 部署後驗證（你在自己的環境跑）

先把 `wrangler deploy` 印出的**實際 Worker URL**存成變數（host 是你的帳號 subdomain，未必是帳號名；不要留 `<>` 佔位字元——未加引號的 `<`、`>` 會被 shell 當成重導向）：

```bash
GATEWAY="https://mrl-particle-gateway.<你的帳號subdomain>.workers.dev"   # ← 換成 wrangler deploy 印出的實際 URL（整段取代，勿留角括號）
curl "$GATEWAY/health"      # 應回粒子總數
curl "$GATEWAY/manifest"    # 層/FX/kind 分佈
curl "$GATEWAY/particles?fx=fx04&layer=L2&q=retry&limit=5"
```

## 5. 安全與治理（必讀）

- `wrangler.toml` 用 `REPLACE_AFTER_CREATE` 佔位、`[vars]` 僅 `ORIGIN_SIGNATURE=MrLiouWord` → **無金鑰**。`deploy.sh` 靠你自己的 `wrangler login`，不寫死憑證。
- **治理**：D1/KV/Worker 是**外部 Runtime／映射節點**；**DL580 為唯一母體**，Gateway 部署成功不升格為母體。
- **母體不代部署**：以上皆由你在自有 Cloudflare 帳號執行；母體只提供此指引（待起動）。

## 6. 當下狀態（依 CLAUDE.md 狀態回報約定）

- 本指引（文件）：**PASS（沙盒，2026-12-05）** — 程序說明完整、含逐字 `deploy.sh`；但執行前須先自 #129（`MrliouAI` 線）取得 `cf/` 其餘檔案（見 §0 誠實邊界、§1）。
- Gateway 實際部署：**待起動** — 需你自有 Cloudflare 帳號；母體未代跑、不代持憑證。

origin_signature = `MrLiouWord`
