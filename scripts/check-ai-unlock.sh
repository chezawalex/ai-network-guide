#!/usr/bin/env bash
# AI Network Unlock & Connectivity Checker
# Repo: https://github.com/spmiuska/ai-network-guide
set -u

UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

echo "=========================================="
echo "  AI 网络出口与服务连通性检测 (2026-2027)"
echo "=========================================="

# 1. Exit IP & Geo
echo -n "[出口信息] "
GEO=$(curl -fsS --max-time 8 "https://ipinfo.io/json" 2>/dev/null || true)
if [ -n "$GEO" ]; then
  IP=$(echo "$GEO" | sed -n 's/.*"ip": *"\([^"]*\)".*/\1/p')
  CC=$(echo "$GEO" | sed -n 's/.*"country": *"\([^"]*\)".*/\1/p')
  ORG=$(echo "$GEO" | sed -n 's/.*"org": *"\([^"]*\)".*/\1/p')
  echo "IP=${IP:-unknown} | 地区=${CC:-unknown} | ASN=${ORG:-unknown}"
  if [ "$CC" = "HK" ] || [ "$CC" = "CN" ] || [ "$CC" = "RU" ]; then
    echo "  ⚠️  警告：当前出口地区 ($CC) 不受 Claude / OpenAI / Gemini 官方支持，极易触发封号或不可用！"
  fi
else
  echo "无法获取 ipinfo.io（请检查代理或 TUN 是否已开启）"
fi

echo ""
check_url() {
  local name="$1"
  local url="$2"
  local code
  code=$(curl -sS -o /dev/null -w "%{http_code}" -A "$UA" --max-time 10 "$url" 2>/dev/null || echo "000")
  if [ "$code" = "200" ] || [ "$code" = "301" ] || [ "$code" = "302" ] || [ "$code" = "307" ]; then
    printf "  ✅ %-18s HTTP %s (连通正常)\n" "$name" "$code"
  elif [ "$code" = "403" ]; then
    printf "  ⚠️  %-18s HTTP %s (可能触发 Cloudflare / 地区或 IP 风控)\n" "$name" "$code"
  elif [ "$code" = "000" ]; then
    printf "  ❌ %-18s 超时/无法连接 (请开启 TUN 模式或检查代理端口)\n" "$name"
  else
    printf "  ℹ️  %-18s HTTP %s\n" "$name" "$code"
  fi
}

echo "[服务连通性检测]"
check_url "Claude Web" "https://claude.ai/login"
check_url "Anthropic API" "https://api.anthropic.com/"
check_url "ChatGPT Web" "https://chatgpt.com/"
check_url "OpenAI API" "https://api.openai.com/v1/models"
check_url "Google Gemini" "https://gemini.google.com/"
check_url "Cursor API" "https://api2.cursor.sh/"

echo ""
echo "提示：若出现 403 / 超时或地区为 HK，请切换至干净的美/日/新节点并开启 TUN 模式。"
echo "详细防封与分流指南：https://ainetguide.org/"
