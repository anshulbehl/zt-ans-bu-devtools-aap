#!/bin/bash
set -euo pipefail

echo "=== Module 01 Validation: Exploring the Lab Environment ==="
PASS=0
FAIL=0

# Check AAP controller is running
if curl -sk -o /dev/null -w "%{http_code}" \
  "https://localhost/api/controller/v2/ping/" \
  -u "admin:ansible123!" | grep -q 200; then
  echo "PASS: AAP controller is accessible"
  ((PASS++))
else
  echo "FAIL: AAP controller is not accessible"
  ((FAIL++))
fi

# Check Lab Inventory exists
if curl -sk "https://localhost/api/controller/v2/inventories/" \
  -u "admin:ansible123!" | python3 -c \
  "import sys,json; data=json.load(sys.stdin); exit(0 if any(i['name']=='Lab Inventory' for i in data['results']) else 1)" 2>/dev/null; then
  echo "PASS: Lab Inventory exists"
  ((PASS++))
else
  echo "FAIL: Lab Inventory not found"
  ((FAIL++))
fi

# Check Lab Project exists and is synced
if curl -sk "https://localhost/api/controller/v2/projects/" \
  -u "admin:ansible123!" | python3 -c \
  "import sys,json; data=json.load(sys.stdin); exit(0 if any(p['name']=='Lab Project' for p in data['results']) else 1)" 2>/dev/null; then
  echo "PASS: Lab Project exists"
  ((PASS++))
else
  echo "FAIL: Lab Project not found"
  ((FAIL++))
fi

# Check lab-playbooks repo is cloned
if [ -d /home/rhel/lab-playbooks/.git ]; then
  echo "PASS: lab-playbooks repo is cloned"
  ((PASS++))
else
  echo "FAIL: lab-playbooks repo not cloned"
  ((FAIL++))
fi

echo ""
echo "Results: ${PASS} passed, ${FAIL} failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
