#!/usr/bin/env bash
set -euo pipefail

ALB_DNS=$(terraform -chdir=infrastructure/alb output -raw alb_dns_name 2>/dev/null || echo "")

if [ -z "$ALB_DNS" ]; then
  echo "[-] Could not read ALB DNS name from Terraform outputs. Checking hardcoded fallback or target group..."
  ALB_DNS="devops-portfolio-lab-alb-891893207.us-east-1.elb.amazonaws.com"
fi

echo "================================================="
echo " AWS Production Platform - Operational Health Check"
echo " Target: http://${ALB_DNS}"
echo "================================================="

echo "[*] Testing Root Path (/)..."
ROOT_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://${ALB_DNS}/" || echo "FAILED")
echo "    HTTP Status: ${ROOT_STATUS}"

echo "[*] Testing Health Check Endpoint (/health)..."
HEALTH_RESPONSE=$(curl -s "http://${ALB_DNS}/health" || echo "FAILED")
echo "    Response: ${HEALTH_RESPONSE}"

echo "[*] Testing Portfolio Case Study Route (/projects/aws-production-platform)..."
CASE_STUDY_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://${ALB_DNS}/projects/aws-production-platform" || echo "FAILED")
echo "    HTTP Status: ${CASE_STUDY_STATUS}"

if [ "${ROOT_STATUS}" == "200" ] && [ "${CASE_STUDY_STATUS}" == "200" ]; then
  echo ""
  echo "[+] All endpoints verified operational through Application Load Balancer."
else
  echo ""
  echo "[-] Warning: One or more endpoints returned non-200 status code."
fi
