---
paths:
  - "*.nix"
---

# Nix

## Defaults

- Follow @./Shell-Scripting.md for each embedded script.

- Embedded Bash script prelude:

  ```bash
  set -Eeuo pipefail
  shopt -s inherit_errexit dotglob nullglob extglob failglob globstar
  ```
