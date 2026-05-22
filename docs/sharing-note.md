# Apache APISIX 讀書會分享筆記

## 1. 分享主題

用 Apache APISIX 建立一個簡單的 API Gateway Demo，展示如何統一管理多個後端 API。

---

## 2. 為什麼需要 API Gateway？

當系統越來越多時，API 也會越來越分散。常見情況包含：

- 每個服務有自己的 Host 與 Port
- 每個服務各自處理驗證
- 每個服務各自處理 Log 與監控
- 前端需要知道很多後端 API 位址
- 不容易統一做限流、權限控管與版本切換

API Gateway 可以放在前端與後端服務中間，作為統一入口。

---

## 3. APISIX 在這個 Demo 裡負責什麼？

在這個 Demo 中，APISIX 負責：

- 路由轉發：根據 URL path 轉發到不同後端 API
- API Key 驗證：保護指定 API
- Rate Limit：限制短時間內過量請求
- 統一入口：所有請求先進 APISIX，再進後端服務

---

## 4. Demo 架構

```mermaid
flowchart LR
    Client[使用者 / Browser / curl / Postman] --> Gateway[Apache APISIX\nlocalhost:9080]
    Gateway --> A[Service A API]
    Gateway --> B[Service B API]
```

路由規則：

```text
/service-a/*  -> service-a-api
/service-b/*  -> service-b-api
```

---

## 5. Demo 流程

### Step 1：啟動服務

```bash
docker compose up -d --build
```

### Step 2：確認後端 API

```bash
curl http://localhost:8001/health
curl http://localhost:8002/health
```

### Step 3：透過 APISIX 呼叫 API

```bash
curl http://localhost:9080/service-a/health
curl http://localhost:9080/service-b/health -H "apikey: demo-key"
```

### Step 4：展示 API Key 保護

```bash
curl http://localhost:9080/service-b/health
```

未帶 API Key 應該會失敗。

### Step 5：展示 Rate Limit

```bash
curl http://localhost:9080/service-a/health
curl http://localhost:9080/service-a/health
curl http://localhost:9080/service-a/health
curl http://localhost:9080/service-a/health
```

短時間呼叫太多次會被 Gateway 擋下。

---

## 6. 可以如何套用到實際系統？

可以套用在以下場景：

- 多個平台 API 的統一入口
- 資料查詢 API 的 API Key 管理
- 報表 API 的限流保護
- 跨系統串接 API 的流量控管
- 新舊版本 API 的路由切換
- 微服務或準微服務架構的 API 治理

---

## 7. 分享結論

APISIX 的價值不只是反向代理，而是把 API 共通治理能力集中起來，例如：

- 路由
- 驗證
- 限流
- 監控
- 灰度發布
- API 版本管理

當 API 數量變多時，API Gateway 可以降低後端服務重複開發與維運成本。
