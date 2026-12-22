#!/usr/bin/env bash
set -eu -o pipefail

# Read the shared config by itself to exercise hostname matching outside a repository.
# Any nonempty hostname matches ?*, while an empty pattern and a trailing slash do not.
cat >shared.config <<'EOF'
[test]
    value = shared
[includeIf "hostname:?*"]
    path = ~/machine.config
[includeIf "hostname:"]
    path = inactive.config
[includeIf "hostname:?*/"]
    path = inactive.config
EOF
printf '[test]\n    value = machine\n' >machine.config
printf '[test]\n    value = inactive\n' >inactive.config

if git var GIT_HOSTNAME >/dev/null 2>&1; then
    HOME="$PWD" git config --includes --file shared.config --get-all test.value >expected
else
    # Git without hostname conditions cannot supply the baseline.
    printf 'shared\nmachine\n' >expected
fi
