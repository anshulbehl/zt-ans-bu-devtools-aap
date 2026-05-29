#!/bin/bash
set -euo pipefail

echo "=== Module 01 Solve: Exploring the Lab Environment ==="

# Verify AAP controller is accessible
curl -sk -o /dev/null -w "%{http_code}" \
  "https://localhost/api/controller/v2/ping/" \
  -u "admin:ansible123!" | grep -q 200

# Verify Gitea is accessible
curl -sk -o /dev/null -w "%{http_code}" \
  "https://gitea-${GUID}.${DOMAIN}" | grep -qE "200|302"

# Verify the lab-playbooks repo exists in Gitea
curl -sk -o /dev/null -w "%{http_code}" \
  "https://gitea-${GUID}.${DOMAIN}/api/v1/repos/student/lab-playbooks" \
  -u "gitea:ansible123!" | grep -q 200

# Clone the repo if not present
if [ ! -d /home/rhel/lab-playbooks/.git ]; then
  sudo -u rhel git clone \
    "http://gitea:ansible123!@gitea:3000/student/lab-playbooks.git" \
    /home/rhel/lab-playbooks
fi

echo "=== Module 01 solve complete ==="
