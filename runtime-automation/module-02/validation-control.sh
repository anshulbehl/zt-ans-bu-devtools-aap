#!/bin/bash
set -euo pipefail

echo "=== Module 02 Validation: Writing and Running Your First Playbook ==="
PASS=0
FAIL=0

AAP_HOST="https://localhost"
AAP_USER="admin"
AAP_PASS="ansible123!"

# Check that a playbook file exists in the repo
if [ -f /home/rhel/lab-playbooks/hello.yml ] || \
   ls /home/rhel/lab-playbooks/*.yml 2>/dev/null | grep -qv "requirements"; then
  echo "PASS: Playbook file exists in lab-playbooks"
  ((PASS++))
else
  echo "FAIL: No playbook file found in lab-playbooks"
  ((FAIL++))
fi

# Check that a job template has been created (not just the default ones)
JT_COUNT=$(curl -sk "${AAP_HOST}/api/controller/v2/job_templates/" \
  -u "${AAP_USER}:${AAP_PASS}" | \
  python3 -c "import sys,json; print(json.load(sys.stdin)['count'])" 2>/dev/null)

if [ "${JT_COUNT:-0}" -ge 1 ]; then
  echo "PASS: At least one job template exists"
  ((PASS++))
else
  echo "FAIL: No job templates found"
  ((FAIL++))
fi

# Check that at least one job has been run
JOB_COUNT=$(curl -sk "${AAP_HOST}/api/controller/v2/jobs/" \
  -u "${AAP_USER}:${AAP_PASS}" | \
  python3 -c "import sys,json; print(json.load(sys.stdin)['count'])" 2>/dev/null)

if [ "${JOB_COUNT:-0}" -ge 1 ]; then
  echo "PASS: At least one job has been executed"
  ((PASS++))
else
  echo "FAIL: No jobs have been executed"
  ((FAIL++))
fi

# Check that at least one job completed successfully
SUCCESS=$(curl -sk "${AAP_HOST}/api/controller/v2/jobs/?status=successful" \
  -u "${AAP_USER}:${AAP_PASS}" | \
  python3 -c "import sys,json; print(json.load(sys.stdin)['count'])" 2>/dev/null)

if [ "${SUCCESS:-0}" -ge 1 ]; then
  echo "PASS: At least one job completed successfully"
  ((PASS++))
else
  echo "FAIL: No successful job completions found"
  ((FAIL++))
fi

echo ""
echo "Results: ${PASS} passed, ${FAIL} failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
