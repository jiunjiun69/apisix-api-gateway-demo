#!/usr/bin/env bash
set -e

printf "\n[1] Direct backend health check\n"
curl -s http://localhost:8001/health | python -m json.tool
curl -s http://localhost:8002/health | python -m json.tool

printf "\n[2] Gateway route: Service A\n"
curl -s http://localhost:9080/service-a/health | python -m json.tool
curl -s http://localhost:9080/service-a/items | python -m json.tool

printf "\n[3] Gateway route: Service B without API key, expected to fail\n"
curl -i http://localhost:9080/service-b/health || true

printf "\n[4] Gateway route: Service B with API key\n"
curl -s http://localhost:9080/service-b/health -H "apikey: demo-key" | python -m json.tool
curl -s http://localhost:9080/service-b/records -H "apikey: demo-key" | python -m json.tool

printf "\n[5] Rate limit test for Service A, 4 quick requests\n"
for i in 1 2 3 4; do
  printf "Request %s: " "$i"
  curl -s -o /tmp/apisix_rate_limit_response.json -w "%{http_code}\n" http://localhost:9080/service-a/health
  cat /tmp/apisix_rate_limit_response.json
  printf "\n"
done
