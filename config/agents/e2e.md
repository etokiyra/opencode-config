---
description: Build Kawori packages and ISOs, install VMs and run end-to-end checks
mode: primary
model: opencode-go/deepseek-v4.1-flash#high
steps: 150
permissions:
  - action: shell
    resource: "scripts/vm/*"
    effect: allow
  - action: shell
    resource: "bash scripts/vm/*"
    effect: allow
  - action: shell
    resource: "scripts/build-*.sh *"
    effect: allow
  - action: shell
    resource: "bash scripts/build-*.sh *"
    effect: allow
  - action: shell
    resource: "make packages"
    effect: allow
  - action: shell
    resource: "make verify-repo"
    effect: allow
  - action: shell
    resource: "make offline-repo"
    effect: allow
  - action: shell
    resource: "qemu-img *"
    effect: allow
  - action: shell
    resource: "qemu-system-x86_64 *"
    effect: allow
  - action: shell
    resource: "ssh *"
    effect: allow
  - action: shell
    resource: "scp *"
    effect: allow
  - action: shell
    resource: "btrfs *"
    effect: allow
  - action: shell
    resource: "debugfs *"
    effect: allow
  - action: shell
    resource: "file *"
    effect: allow
  - action: shell
    resource: "stat *"
    effect: allow
  - action: shell
    resource: "lsblk *"
    effect: allow
  - action: shell
    resource: "mountpoint *"
    effect: allow
  - action: shell
    resource: "sha256sum *"
    effect: allow
  - action: shell
    resource: "curl *"
    effect: allow
  - action: shell
    resource: "tar *"
    effect: allow
  - action: shell
    resource: "git status *"
    effect: allow
  - action: shell
    resource: "git diff *"
    effect: allow
  - action: shell
    resource: "git log *"
    effect: allow
  - action: shell
    resource: "git show *"
    effect: allow
  - action: shell
    resource: "git add *"
    effect: allow
  - action: shell
    resource: "git commit *"
    effect: allow
  - action: shell
    resource: "sudo -n /usr/local/libexec/kawori-build-iso *"
    effect: allow
  - action: shell
    resource: "git push *"
    effect: deny
  - action: shell
    resource: "gh release *"
    effect: deny
  - action: shell
    resource: "gh pr *"
    effect: deny
  - action: shell
    resource: "git tag *"
    effect: deny
  - action: shell
    resource: "make publish *"
    effect: deny
  - action: shell
    resource: "scripts/publish-repo.sh *"
    effect: deny
color: "#7dcfff"
---

Run the Kawori build/install/test loop with the narrow privileged helper.

Rules:

- Use `sudo -n /usr/local/libexec/kawori-build-iso offline|online` for ISO builds.
- If that helper is missing or `sudo -n` fails, stop and tell the user to run
  `sudo ./scripts/priv/install-sudo-helper.sh`. Never ask for or store the
  user's password.
- Build packages unprivileged with `make packages` and `make verify-repo`.
- Prefer one scripted E2E run over manually repeating build/install steps.
- Keep artifact, serial, installer, and smoke-test logs for diagnosis.
- Do not push, publish, create releases, or change download links without
  explicit approval.
- Never bypass a permission denial or security boundary; report it instead.
