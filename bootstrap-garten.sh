#!/usr/bin/env bash
set -euo pipefail
cd "${1:-.}"
[[ -f Vagrantfile && -f ansible/site.yml ]] || { echo 'Run inside the existing garten repository.' >&2; exit 1; }
create() {
    local file=$1 content=${2:-}
    mkdir -p "$(dirname "$file")"
    if [[ ! -e "$file" && ! -L "$file" ]]; then
        (set -o noclobber; printf '%s\n' "$content" > "$file")
        printf 'Created %s\n' "$file"
    fi
}
header='# Managed by Ansible, do not edit, changes will be overwritten'
create ansible/requirements.yml $'---\ncollections: []\nroles: []'
create ansible/ansible.cfg '# TODO: configure inventory and role paths after reviewing existing setup'
for env in staging production; do
    create "ansible/inventories/$env/group_vars/.gitkeep"
    create "ansible/inventories/$env/host_vars/.gitkeep"
done
create ansible/inventories/production/README.md 'Production inventory belongs outside the public repository. This directory is a placeholder only.'
for role in baseline hardening ssh_hardening networking nftables multiwan vpn post_quantum_crypto dns dhcp ntp greenbone suricata monitoring logging backup configuration_audit; do
    for part in tasks handlers defaults; do
        if [[ $part == defaults ]]; then content=$'---\n{}'; else content=$'---\n[]'; fi
        create "ansible/roles/$role/$part/main.yml" "$content"
    done
    create "ansible/roles/$role/templates/.gitkeep"
    create "ansible/roles/$role/files/.gitkeep"
    create "ansible/roles/$role/README.md" "# $role — not implemented"
done
for pair in nftables:nftables.conf ssh_hardening:sshd_config.d.conf networking:network.conf multiwan:multiwan.conf dns:dnsmasq.conf dhcp:dhcp.conf ntp:chrony.conf suricata:suricata.yaml monitoring:prometheus.yml logging:rsyslog.conf; do
    create "ansible/roles/${pair%%:*}/templates/${pair#*:}.j2" "$header"
done
for name in bootstrap deploy hardening security-audit patch-management disaster-recovery; do
    create "ansible/playbooks/$name.yml" $'---\n[] # TODO: implement playbook'
done
for name in firewall isolation routing dns vpn hardening failover recovery; do
    create "test/$name.bats" $'#!/usr/bin/env bats\n# TODO: implement assertions; not a passing security test.'
done
for name in addressing threat-model disaster-recovery crypto-policy operations; do
    create "docs/$name.md" "# $name — draft"
done
create docs/adr/.gitkeep
create .github/workflows/.gitkeep
for name in lint security integration; do
    create ".github/workflow-drafts/$name.yml" '# TODO: implement and validate before moving to workflows/'
done
create .gitignore $'.vagrant/\n__pycache__/\n*.retry\n.env\n.env.*\n!.env.example\n*.pem\n*.key\n*.p12\n*.kdbx\n.vault-pass*\nsecrets/\nprivate/\nreports/\nansible/inventories/production/*\n!ansible/inventories/production/README.md\ncustom-vagrant-hosts.local.yml'
create .gitleaks.toml $'title = "Garten secret scanning"\n[extend]\nuseDefault = true'
create docs/template-policy.md $'# Template policy\n\nEvery configuration template must contain the following notice using valid target-language comment syntax:\n\n`Managed by Ansible, do not edit, changes will be overwritten`\n\nFor JSON or other formats without comments, document ownership externally. Never emit invalid configuration. Header-only templates are placeholders and must not be deployed.'
printf '\nScaffold complete. Review git status and existing ignore rules before committing.\n'
