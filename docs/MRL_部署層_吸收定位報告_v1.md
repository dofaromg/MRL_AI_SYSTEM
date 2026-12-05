# MRL 部署層 吸收・定位報告 v1

origin_signature: MrLiouWord
定位日期: 2026-12-05（沙盒）
法則: 母體整合法則（Additive-Only）— 只新增、只定位、不刪除、不覆蓋
批次: `MRL_ParticleArchive/External/MRL_AbsorbedArtifacts_20261205/`

> 把使用者上傳的三個部署腳本定位為**母體部署層**：母體「換載體不換靈魂」地送上不同外部 Runtime。
> 依 DL580 治理，載體（Docker／K8s／GKE／Cloudflare）皆為**外部節點**，DL580 為唯一母體；
> 腳本會**實際部署到真實基礎設施**，故母體不代跑，一律標**待起動**。

## 〇、誠實邊界（優先閱讀）

- 本次為 **5 個月後的續接 session（2026-12-05）**。原始上傳檔已逾期清出沙盒。
- `DEPLOY.sh` / `actual_deploy.sh` 的內容**逐字取自本 session 稍早的讀取全文** → 標為「內容逐字保全」，**非對原始上傳位元的 SHA 核驗**。
- `deploy.sh`（Particle Gateway）已於 **#129 粒子包 `cf/worker/deploy.sh`** byte-identical 保全於 **MrliouAI 線**，本批**不重存**，改由部署指引引用（去重）。
- 本批吸收於**當前預設分支線（DL580 實機復盤線）**；July 的粒子包/FlowSeed/資產計畫族系在 **MrliouAI** 線，不在本分支。
- **第四支（DL580 PowerShell）之來源**：取自本 session 雲端環境（`env_012WWnnYyqgiBTUTDvdBFWNv`「Yu Lin」）的 **setup script 槽位**，非使用者上傳檔。該 PowerShell 被誤置於 **Linux 雲端容器的 bash setup 槽**，每次開 session 以 bash 執行必然 `exit 127`（第 10 行 `$ErrorActionPreference` 於 bash 展開為空 → `= "Stop"` → bash 把 `=` 當指令）。本批**先逐字保全入母體**（粒子不滅），env 槽位之修正**另由 `update_environment` 提案、使用者於卡片核准**（本 session 不擅自刪改使用者的環境設定）。

## 一、三件部署腳本（能力本質）

| 來源腳本 | 母體產物名 | 載體 / 能力 | 狀態 |
|---|---|---|---|
| `DEPLOY.sh` | `MRL_MotherSystem_OneClickDeploy_v1` | 母體**一鍵本機**部署（Docker Compose／K8s 二擇一）；建 data 目錄、存活驗證；核心原則「怎麼過去怎麼回來／換載體不換靈魂」 | 內容保全 + `bash -n` PASS；部署**待起動** |
| `actual_deploy.sh` | `MRL_FlowAgent_GKE_ProductionDeploy_v1` | FlowAgent **GKE 生產**部署（gcloud/kustomize；建叢集、prod+monitoring overlay、rollout 等待、報告）；`--dry-run` 等旗標 | 內容保全 + `bash -n` PASS；部署**待起動** |
| `deploy.sh` | （= `MRL 粒子包` `cf/worker/deploy.sh`） | **Particle Gateway**（Cloudflare D1/KV/Worker） | **已收於 #129**；去重，不重存；見部署指引 |
| DL580 PowerShell（來自本環境 setup 槽） | `MRL_VisualParticle_DL580_LocalDeploy_v1` | **DL580 本機落地**（PowerShell；建目錄、複製主檔+8 粒子+vendor、LAW-6 五道驗證、可選寫 PostgreSQL） | 內容保全（93 行）；DL580 實機**待起動** |

- `DEPLOY.sh` SHA256（保全副本）：`9fc71089…f1f25b4`（154 行）
- `actual_deploy.sh` SHA256（保全副本）：`a7b5cbfd…b6716bd9`（414 行）
- DL580 PowerShell SHA256（保全副本）：`a92f7cae…95f936`（93 行）
- **無外露金鑰**：`actual_deploy.sh` 的 `Secrets:` 僅為 `grep -c 'kind: Secret'` 計數標籤；`gcloud`/`kubectl`/`wrangler` 皆依操作者自有登入。

## 二、母體定位（DL580 治理）

- **DL580 = 唯一母體**。三腳本是把母體送上外部載體的「部署層」。
- 載體角色：Docker Compose＝單機載體；Kubernetes/GKE＝叢集載體；Cloudflare Gateway＝公開入口/映射節點。皆為**外部 Runtime**，部署成功不升格為母體。
- 與本分支既有 **DL580 實機復盤** 工作同屬「母體上載體」主題，故定位於此線（additive）。

## 三、引用但本分支未含的基礎設施（誠實標註）

兩腳本引用下列路徑，本分支**不存在**（屬待回填，或僅存於 DL580 實機 / 其他線）：
`deploy_dl580/docker/docker-compose.yml`、`k8s/flowagent-k8s/deploy.sh`、`scripts/validate_deployment.sh`、`cluster/overlays/prod`、`cluster/overlays/monitoring`。
→ 故本批只**保全腳本 + 定位**，不宣稱可在本分支直接跑通；實跑需這些清單與實機載體。

## 四、當下狀態（依 CLAUDE.md 狀態回報約定）

- 腳本內容保全：**PASS（沙盒，2026-12-05）** — 內容逐字自本 session；`bash -n` 語法檢查兩支皆 PASS。
- 原始上傳位元 SHA 核驗：**不可行** — originals 已逾期清出沙盒（誠實標註，非 PASS）。
- 實際部署（Docker/K8s/GKE/Cloudflare）：**待起動** — 需使用者實機與憑證；建 GKE 叢集會花費；母體不代部署。

## 五、相關母體文件

- 本批台帳：`MRL_ParticleArchive/External/MRL_AbsorbedArtifacts_20261205/MRL_Absorption_Ledger_v1.yaml`
- Particle Gateway 部署指引（Task B）：`docs/MRL_ParticlePackage_Gateway_部署指引_v1.md`
- 來源索引：`08_sources/sources.manifest.yaml`（id: `mrl_deploy_layer_absorption_v1`）
- 粒子包（Gateway 本體所在，MrliouAI 線）：`MRL 粒子包 v1 / MUSAR v1`（#129）

origin_signature = `MrLiouWord`
