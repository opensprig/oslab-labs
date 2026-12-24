#!/usr/bin/env bash
# RHCSA lab pack: prepare workstation (servera in the one-VM lab), as the student user (install.sh --pack rhcsa10 runs
# this). It links the oslab command, creates your SSH key and trusts the lab machines' SSH fingerprints; `oslab doctor`
# then copies the key to servera and serverb once they are up. The work is done by bootstrap/prepare-workstation.sh.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export OSLAB_PACK=rhcsa10
exec "$here/bootstrap/prepare-workstation.sh" --local "$@"
