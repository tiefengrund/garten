# Contributing to Hacienda

Contributions to a small, autonomous, security-focused infrastructure are welcome. The objective is maintainable, auditable automation, not maximum complexity. Security, availability and maintainability are equally important.

## Getting started

Read [README.md](README.md), [architecture](docs/architecture.md) and [SECURITY.md](SECURITY.md). Check existing issues before starting substantial changes. Discuss architectural changes before implementation.

Fork the repository, create a focused branch and work in an isolated Vagrant environment. Never use live production systems or real credentials for development.

```bash
git clone <your-fork-url>
cd garten
git switch -c feat/example
vagrant validate
vagrant status
```

The existing Vagrant provider, dynamic inventory interface and BATS wrapper must still be documented and validated. Inspect `Vagrantfile`, `scripts/inventory.py` and `test/runbats.sh` before running provisioning or tests. Do not assume a production inventory is safe to use.

## Repository layout

| Path | Purpose |
|---|---|
| `Vagrantfile` | Virtual test environment |
| `vagrant-hosts.yml`, `custom-vagrant-hosts.yml` | Host definitions |
| `vagrant-groups.yml` | Inventory grouping |
| `scripts/inventory.py` | Dynamic inventory |
| `ansible/site.yml` | Main playbook |
| `ansible/group_vars/` | Shared configuration |
| `ansible/roles/` | Planned reusable roles |
| `test/` | BATS integration tests |
| `docs/` | Architecture and operational documentation |

## Ansible conventions

- Prefer declarative modules over shell commands; use fully qualified collection names.
- Make tasks idempotent and use handlers for necessary service restarts.
- Put configurable values in defaults or inventory variables; avoid hardcoded production values.
- Use meaningful task names, scoped privilege escalation and explicit file permissions.
- Validate configuration before activation; provide safe rollback for firewall, routing and SSH changes.
- Protect sensitive output with `no_log` where appropriate. Never place secrets in task names or examples.
- Document supported platforms, role dependencies, variables and expected side effects.
- Avoid unrelated refactoring and unnecessary dependencies.

## Testing

Run applicable checks locally. The following commands are proposed tooling, not a claim that CI or all dependencies are already configured:

```bash
vagrant validate
ansible-lint ansible/
yamllint ansible/
ansible-playbook --syntax-check ansible/site.yml
```

Use the verified test inventory for integration runs. Provision twice and verify that the second run produces no unintended changes. Run the existing BATS wrapper according to its documented interface once validated.

Security changes must include positive and negative tests: permitted traffic succeeds, denied traffic fails, and failures are not merely caused by unreachable targets. Test VPN loss, WAN failover, DNS/IPv6 leaks and local offline functionality when affected. Ensure Vagrant management interfaces cannot bypass the tested network paths.

## Pull requests

Keep changes small and reviewable. Explain the problem, implementation, security implications, dependencies, test evidence and rollback procedure. Update documentation and tests in the same change. Mark unverified behavior explicitly.

Suggested commit convention:

```text
feat: add isolated OT network
fix: prevent VPN bypass during failover
test: verify guest network isolation
docs: document gateway recovery
refactor: simplify firewall role
```

Do not include real production data, credentials, private scan reports or unrelated generated files. Follow the repository's existing LICENSE; do not introduce incompatible third-party material.

## Proposed CI and review gates

```mermaid
flowchart TD
    A[Pull request] --> B[Lint and syntax checks]
    A --> C[Secret and dependency scanning]
    B --> D[Isolated integration tests]
    C --> D
    D --> E{Checks and review passed?}
    E -->|No| F[Revise change]
    F --> A
    E -->|Yes| G[Merge]
    G --> H[Local maintainer approval]
    H --> I[Local deployment]
```

GitHub Actions must have minimal permissions and no production access. Pin external actions to reviewed commit SHAs. Vagrant integration on hosted runners is subject to provider and virtualization support; use an isolated runner or local tests if necessary. Never expose a privileged production runner to untrusted pull requests.

## Architecture changes

Document significant decisions with context, alternatives, consequences and verification criteria. Preserve local autonomy, network isolation, crypto-agility and reproducibility. A full Zero Trust architecture, Kubernetes and service mesh are outside the current scope. New components need a clear operational benefit that justifies their attack surface and maintenance cost.

## Security reports

Follow [SECURITY.md](SECURITY.md). Do not disclose exploitable vulnerabilities in public pull requests or issues before coordinated remediation.

## Definition of done

- [ ] Change is focused and documented.
- [ ] No secrets or private deployment information included.
- [ ] Relevant lint and syntax checks pass.
- [ ] Integration and security tests pass or limitations are documented.
- [ ] Idempotence and rollback considered.
- [ ] Security and availability implications reviewed.
- [ ] Production deployment remains a separate, locally approved action.
