#!/bin/bash
set -euo pipefail

echo "=== Module 02 Solve: Writing and Running Your First Playbook ==="

GITEA_URL="http://gitea:ansible123!@gitea:3000"
AAP_HOST="https://localhost"
AAP_USER="admin"
AAP_PASS="ansible123!"

# Ensure the repo is cloned
if [ ! -d /home/rhel/lab-playbooks/.git ]; then
  sudo -u rhel git clone \
    "${GITEA_URL}/student/lab-playbooks.git" \
    /home/rhel/lab-playbooks
fi

# Create a sample playbook
sudo -u rhel tee /home/rhel/lab-playbooks/hello.yml > /dev/null << 'EOF'
---
- name: Hello World Playbook
  hosts: all
  gather_facts: false
  tasks:
    - name: Print a greeting
      ansible.builtin.debug:
        msg: "Hello from {{ inventory_hostname }}!"

    - name: Gather basic facts
      ansible.builtin.setup:
        gather_subset:
          - min

    - name: Display OS information
      ansible.builtin.debug:
        msg: "Running {{ ansible_distribution }} {{ ansible_distribution_version }}"
EOF

# Commit and push
cd /home/rhel/lab-playbooks
sudo -u rhel git add hello.yml
sudo -u rhel git commit -m "Add hello world playbook" || true
sudo -u rhel git push origin main || true

# Generate OAuth token
CONTROLLER_OAUTH_TOKEN=$(curl -sk -X POST \
  "${AAP_HOST}/api/controller/v2/tokens/" \
  -H "Content-Type: application/json" \
  -u "${AAP_USER}:${AAP_PASS}" \
  -d '{"description":"module-02-solve","application":null,"scope":"write"}' | \
  python3 -c "import sys,json; print(json.load(sys.stdin)['token'])" 2>/dev/null)

# Sync the project
PROJECT_ID=$(curl -sk "${AAP_HOST}/api/controller/v2/projects/" \
  -H "Authorization: Bearer ${CONTROLLER_OAUTH_TOKEN}" | \
  python3 -c "import sys,json; data=json.load(sys.stdin); print(next(p['id'] for p in data['results'] if p['name']=='Lab Project'))" 2>/dev/null)

curl -sk -X POST \
  "${AAP_HOST}/api/controller/v2/projects/${PROJECT_ID}/update/" \
  -H "Authorization: Bearer ${CONTROLLER_OAUTH_TOKEN}" \
  -H "Content-Type: application/json"

sleep 15

# Create job template
curl -sk -X POST \
  "${AAP_HOST}/api/controller/v2/job_templates/" \
  -H "Authorization: Bearer ${CONTROLLER_OAUTH_TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Hello World",
    "job_type": "run",
    "inventory": 2,
    "project": '"${PROJECT_ID}"',
    "playbook": "hello.yml",
    "credential": 2
  }'

# Get job template ID and launch
JT_ID=$(curl -sk "${AAP_HOST}/api/controller/v2/job_templates/" \
  -H "Authorization: Bearer ${CONTROLLER_OAUTH_TOKEN}" | \
  python3 -c "import sys,json; data=json.load(sys.stdin); print(next(j['id'] for j in data['results'] if j['name']=='Hello World'))" 2>/dev/null)

curl -sk -X POST \
  "${AAP_HOST}/api/controller/v2/job_templates/${JT_ID}/launch/" \
  -H "Authorization: Bearer ${CONTROLLER_OAUTH_TOKEN}" \
  -H "Content-Type: application/json"

echo "=== Module 02 solve complete ==="
