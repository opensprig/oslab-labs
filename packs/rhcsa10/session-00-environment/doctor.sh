#!/usr/bin/env bash
# RHCSA lab pack: the environment check `oslab doctor` and Check my lab run (names, network, SSH, sudo, OS version and
# SELinux of workstation, servera and serverb, or of servera in the one-VM lab). The work is done by
# bootstrap/verify-env.sh; oslab doctor then offers its fixes (bootstrap/fix-node.sh).
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export OSLAB_PACK=rhcsa10
exec bash "$here/bootstrap/verify-env.sh" "$@"
