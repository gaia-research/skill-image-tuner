# Handoff: five-rule audit remediation (skill-image-tuner)

Audit: https://github.com/gaia-research/skill-image-tuner/issues/3 (umbrella gaia-research/gaia-skill-tree#2668). Independent review: pending (separate reviewer, recorded by campaign lead).

## Findings addressed
- F1 (rule 5, minor): the strict-mode piped-installer fix in e63254d had no regression check.

## Implementation
- `tests/install-piped.sh`: pipes `install.sh` (or a path given as argument) into `bash -s -- -y -t <tmp>` from a temp cwd with a temp HOME, curl stubbed on PATH to copy from the checkout (offline). Fails if the exit code is nonzero, stderr contains `unbound variable`, or any of the four installed files is missing.
- `README.md`: new one-line "Development" section naming the command.
- Installer, HUD and creative workflow untouched. The `tests/` and `docs/handoffs/` files are not in the installer's FILES list, so they are not copied into skills dirs.

## Validation evidence
- `tests/install-piped.sh` on HEAD installer: exit 0, "PASS: piped install clean".
- `tests/install-piped.sh <(git show e63254d^:install.sh saved to a file)`: exit 1, prints `bash: line 145: BASH_SOURCE[0]: unbound variable`, "FAIL".
- No network, credentials, or writes outside mktemp were used.

## Real usage
Ran the script itself against the real install.sh and the pre-fix install.sh, as above.

## Findings not addressed
None.

## Limitations
- Stub assumes curl is called as `curl -fsSL <url> -o <dest>`; if the installer's curl flags change the stub must follow.
- Not wired into CI by design (no blanket CI).

## Owner decisions
None required.
