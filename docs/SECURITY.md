# Security Policy

## Security by Design — not Security by Obscurity

Hacienda is a publicly auditable infrastructure-as-code project for a private, autonomous site. Security must not depend on secrecy of the source code, reference topology, firewall rules or cryptographic algorithms. Assume an attacker knows the implementation.

This does not mean publishing credentials or deployment-specific operational data. Public code and private production state are strictly separated.

## Security principles

- Default-deny inbound and inter-zone traffic; explicitly authorize required flows.
- Least privilege, network segmentation and minimal attack surface.
- Reproducible, idempotent configuration through Ansible; Git is the source of truth.
- Crypto-agility and standardized hybrid post-quantum cryptography where supported and verified.
- Local autonomy: essential building functions must remain usable without WAN, VPN or cloud services.
- Fail closed for VPN-protected Internet traffic, including during boot and WAN failover.
- No public management interfaces; no production credentials or network access for public CI.
- Defense in depth without introducing a full Zero Trust architecture or unnecessary orchestration layers.

## Threat model

Assume public knowledge of the implementation, hostile WANs, compromised IoT devices, malicious dependencies, stolen credentials, configuration errors and physical equipment theft. Consider long-term confidentiality against harvest-now-decrypt-later attacks. Physical sabotage and sophisticated hardware attacks are not fully mitigated by this project.

## Supported versions

The project is in initial development. No stable release or security support SLA has been established. Security fixes are intended for the default branch. Do not treat development snapshots as production-ready.

## Reporting a vulnerability

Please do not publish exploitable details, credentials, production addresses or scan results in public issues or pull requests.

Use GitHub's private vulnerability reporting feature under **Security → Report a vulnerability**, once enabled by the maintainer. If unavailable, request a private reporting channel in an issue without disclosing sensitive details. No dedicated security email has been established yet.

Include the affected component and commit, prerequisites, impact, minimal reproduction steps in an isolated environment, and suggested mitigation if available. Redact secrets and personal information. Do not test against the maintainer's live infrastructure or third-party systems without explicit authorization.

The maintainer will aim to acknowledge, reproduce, assess and remediate reports, then coordinate disclosure with the reporter. No fixed response or disclosure deadline is promised. Public advisories should describe impact, affected versions, mitigation and fixed versions when applicable.

## Secrets and private deployment data

Never commit private keys, VPN tokens, PSKs, eSIM activation codes, passwords, recovery keys, real production inventory, private scan reports or physical device locations. Use Ansible Vault or SOPS for sensitive configuration and store decryption keys separately. Keep production-specific encrypted data private as well.

If a secret is exposed, revoke or rotate it immediately, assess impact and remove it from repository history where appropriate. History rewriting alone does not revoke a secret.

## Supply chain and CI

Pin third-party GitHub Actions to reviewed full commit SHAs. Restrict workflow permissions, avoid executing untrusted pull request code with privileged credentials, and review dependency updates. Use trusted package sources and verify signatures where available. Public CI must never deploy directly to production.

## Verification and operations

Planned controls include Ansible linting, secret scanning, Vagrant integration tests, BATS security assertions, idempotence checks, Greenbone scans and recovery exercises. Test both permitted and denied flows, DNS/IPv6 leaks, VPN failover and offline operation. Use cautious scan profiles for OT devices. Findings and operational logs remain private.

PQC support in NordLynx gateway mode is an open acceptance criterion, not an implemented guarantee. A hybrid key exchange does not imply quantum-resistant authentication.

See [architecture](docs/architecture.md) for the proposed design. Controls described here are requirements until implemented and verified.
