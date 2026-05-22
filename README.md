# Apache APISIX API Gateway Demo

這是一個小型讀書會 Demo 專案，用來展示 Apache APISIX 如何作為 API Gateway，統一管理多個後端 API 服務。

Demo 以 `service-a-api`、`service-b-api` 代表兩個獨立後端服務，方便快速理解 API Gateway 的路由、驗證與限流概念。

---

## 1. Demo 目標

透過 Docker Compose 一次啟動：

- Apache APISIX Gateway
- Service A API：模擬一般業務 API
- Service B API：模擬資料查詢 API

使用者只需要打 APISIX 的統一入口：

```text
http://localhost:9080
```

APISIX 會根據 URL 路徑轉發到不同後端服務：

```text
/service-a/*  -> service-a-api:8000
/service-b/*  -> service-b-api:8000
```

---

## 2. 架構圖

```mermaid
flowchart LR
    Client[curl / Browser / Postman] --> APISIX[Apache APISIX Gateway\nlocalhost:9080]
    APISIX --> ServiceA[service-a-api\ncontainer:8000\nhost:8001]
    APISIX --> ServiceB[service-b-api\ncontainer:8000\nhost:8002]
```

---

## 3. 專案結構

```text
apisix-api-gateway-demo/
├── README.md
├── docker-compose.yml
├── apisix/
│   ├── config.yaml
│   └── apisix.yaml
├── services/
│   ├── service-a-api/
│   │   ├── Dockerfile
│   │   ├── main.py
│   │   └── requirements.txt
│   └── service-b-api/
│       ├── Dockerfile
│       ├── main.py
│       └── requirements.txt
├── docs/
│   └── sharing-note.md
└── scripts/
    ├── test-curl.sh
    └── test-curl.ps1
```

---

## 4. 啟動方式

### 4.1 啟動 Demo

```bash
docker compose up -d --build
```

### 4.2 查看容器狀態

```bash
docker compose ps
```

你應該會看到：

```text
apisix-gateway-demo
service-a-api-demo
service-b-api-demo
```

---

## 5. 測試方式

### 5.1 直接打後端服務

這一步是確認兩個後端 API 本身有正常啟動。

```bash
curl http://localhost:8001/health
curl http://localhost:8002/health
```

預期會看到類似：

```json
{
  "service": "service-a-api",
  "status": "ok"
}
```

```json
{
  "service": "service-b-api",
  "status": "ok"
}
```

---

### 5.2 透過 APISIX Gateway 呼叫 Service A

```bash
curl http://localhost:9080/service-a/health
curl http://localhost:9080/service-a/items
curl http://localhost:9080/service-a/items/1
```

APISIX 會將 `/service-a/*` 的請求轉發到 `service-a-api`。

---

### 5.3 透過 APISIX Gateway 呼叫 Service B

Service B 在 APISIX 層有啟用 API Key 驗證。

未帶 API Key：

```bash
curl http://localhost:9080/service-b/health
```

預期會失敗。

帶 API Key：

```bash
curl http://localhost:9080/service-b/health -H "apikey: demo-key"
curl http://localhost:9080/service-b/records -H "apikey: demo-key"
curl http://localhost:9080/service-b/records/R001 -H "apikey: demo-key"
```

預期會成功。

---

### 5.4 測試 Rate Limit

Service A 在 APISIX 層有設定限流：

```text
10 秒內最多 3 次
```

連續執行：

```bash
curl http://localhost:9080/service-a/health
curl http://localhost:9080/service-a/health
curl http://localhost:9080/service-a/health
curl http://localhost:9080/service-a/health
```

第 4 次可能會看到：

```json
{
  "error_msg": "Too many requests. Please try again later."
}
```

---

## 6. 一鍵測試腳本

Linux / macOS / Git Bash：

```bash
bash scripts/test-curl.sh
```

Windows PowerShell：

```powershell
.\scripts\test-curl.ps1
```

---

## 7. 關閉 Demo

```bash
docker compose down
```

如果想連 image 一起清掉：

```bash
docker compose down --rmi local
```

---

## 8. 讀書會可以強調的重點

這個 Demo 主要不是展示複雜微服務架構，而是用最小可執行範例說明：

- 多個後端 API 可以透過 Gateway 統一入口
- 前端或使用者不需要知道後端服務實際位置
- 認證、限流、路由可以集中在 Gateway 層管理
- 後端服務可以更專注在商業邏輯
- API 數量變多時，API Gateway 可以降低治理與維運成本

---

## 9. 注意事項

- 本專案僅供本機 Demo 與讀書會分享使用。
- `demo-key` 僅為示範用 API Key，正式環境不可使用這種簡單金鑰。
