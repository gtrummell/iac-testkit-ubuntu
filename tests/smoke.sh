#!/usr/bin/env bash
# Checks that every bundled tool runs. Run inside the image: make test-image
set -u
export PYTHONWARNINGS=ignore

failures=0
check() {
  local name="$1" out; shift
  if out="$("$@" 2>&1)"; then
    printf 'ok    %-22s %s\n' "$name" "$(grep -v -i warning <<< "$out" | head -n 1)"
  else
    printf 'FAIL  %-22s %s\n' "$name" "$out"
    failures=$((failures + 1))
  fi
}

check ansible              ansible --version
check ansible-lint         ansible-lint --offline --version
check molecule             bash -c 'molecule --version | grep "^molecule"'
check molecule-docker      bash -c 'molecule drivers | grep -w docker'
check testinfra            /opt/iac-testkit/venv/bin/python -c 'import testinfra; print("imported")'
check yamllint             yamllint --version
check terraform            terraform version
# CentOS also has an unrelated /usr/sbin/packer, so make sure this is HashiCorp's
check packer               bash -c 'packer version | grep "^Packer v"'
check vault                vault version
check consul               consul version
check docker               docker --version
check docker-buildx        docker buildx version
check docker-compose       docker-compose version
check aws                  aws --version
check jq                   jq --version
check terratest_log_parser terratest_log_parser --help
check git                  git --version
check gcc                  gcc --version
check make                 make --version

# Run a real playbook at the path the README documents
playbook="$(mktemp -d)/smoke.yml"
cat > "$playbook" <<'YAML'
- hosts: localhost
  connection: local
  tasks:
    - ansible.builtin.command: jq --version
      changed_when: false
    - ansible.builtin.assert:
        that: ansible_facts.distribution is defined
YAML
check ansible-playbook /usr/local/bin/ansible-playbook "$playbook"

echo
if [ "$failures" -ne 0 ]; then echo "$failures check(s) failed"; exit 1; fi
echo "All checks passed"
