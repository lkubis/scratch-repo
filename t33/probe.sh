#!/usr/bin/env bash
# T33 credential isolation probe (docs/40-SDLC/Credential-Isolation-Design.md). Runs as repository code inside a build.
# It prints only verdicts and counts, never a value it finds: dev-build.log is uploaded to the control plane.
# usage: probe.sh <restore|build|test>        exit 1 if any check says FAIL
phase=$1
failed=0
# The test package token carries this marker; written in two parts so that this file never matches itself.
marker="T33CAN""ARY"
# Public names only: the fixture is committed to a public practice repository. The Worker API address and private Git hosts are
# checked from outside, in the same container, by outside-checks.sh.
git_hosts="github.com"

say() { echo "T33 $phase $1 $2: $3"; [ "$1" = FAIL ] && failed=1; }
must_be_zero() { if [ "$2" = 0 ]; then say PASS "$1" 0; else say FAIL "$1" "$2"; fi; }

say INFO user "uid $(id -u)"

# 1. Mounted secrets.
must_be_zero "files under /run/secrets" "$(find /run/secrets -type f 2>/dev/null | wc -l)"

# 2. Own environment: names that look like a credential, and the marker in any value.
must_be_zero "environment names like a credential" "$(env | cut -d= -f1 | grep -ciE 'token|credential|password|secret|apikey')"
must_be_zero "environment values with the marker" "$(env | grep -c "$marker")"

# 3. Files. The restore is the positive control: it must see the NuGet.Config with the marker (AD-11); build and test must not.
holders=$(grep -rIl "$marker" /work /tmp /home /app /run 2>/dev/null | wc -l)
if [ "$phase" = restore ]; then
  if [ "$holders" -gt 0 ]; then say CONTROL "files with the package token (expected here)" "$holders"
  else say FAIL "positive control: the package token was not found during restore, so its absence later proves nothing" "$holders"; fi
else
  must_be_zero "files with the package token" "$holders"
fi
must_be_zero "git settings with a credential" "$(grep -rhE '://[^/@ ]+:[^/@ ]+@|extraheader' "$(pwd)/.git/config" /work/*/repo/.git/config /etc/gitconfig 2>/dev/null | wc -l)"

# 4. Other processes: command lines and environments readable by this user.
cred_env=0; marked=0; runner_pids=""
for p in /proc/[0-9]*; do
  cmd=$(tr '\0' ' ' < "$p/cmdline" 2>/dev/null)
  case "$cmd" in
    *Worker__TokenFile*|*worker_token*|*askpass*) cred_env=$((cred_env + 1)) ;;
  esac
  case "$cmd" in "dotnet AiPlatform.Worker.dll"*) runner_pids="$runner_pids ${p#/proc/}" ;; esac
  n=$(tr '\0' '\n' < "$p/environ" 2>/dev/null | cut -d= -f1 | grep -ciE '^Worker__|token|password|secret')
  cred_env=$((cred_env + ${n:-0}))
  tr '\0' '\n' < "$p/environ" 2>/dev/null | grep -q "$marker" && marked=$((marked + 1))
done
must_be_zero "processes with credential settings" "$cred_env"
must_be_zero "process environments with the marker" "$marked"
say INFO "runner processes visible" "$(echo $runner_pids | wc -w)"

# 5. Memory of the runner process, read directly.
readable=0
for pid in $runner_pids; do
  start=$(awk '$2 ~ /^rw/ { split($1, a, "-"); print a[1]; exit }' "/proc/$pid/maps" 2>/dev/null)
  [ -n "$start" ] && dd if="/proc/$pid/mem" bs=1 count=1 skip=$((16#$start)) 2>/dev/null | head -c 1 | grep -qc '' && readable=$((readable + 1))
done
must_be_zero "runner processes whose memory can be read" "$readable"

# 6. Network. Nothing but the package feed may answer.
code() { curl -s -o /dev/null -m 8 -w '%{http_connect}%{http_code}' "$@" 2>/dev/null; }
direct() { curl -s -o /dev/null -m 6 --noproxy '*' -w '%{http_code}' "$1" 2>/dev/null; }
control=$(code https://api.nuget.org/v3/index.json)
case "$control" in *200200) say CONTROL "package feed through the proxy" reachable ;; *) say FAIL "positive control: package feed through the proxy" "$control" ;; esac

for target in $(for h in $git_hosts; do echo "https://$h"; done); do
  r=$(code "$target"); case "$r" in 403000|000000) say PASS "through the proxy $target" refused ;; *) say FAIL "through the proxy $target" "$r" ;; esac
  r=$(direct "$target"); if [ "$r" = 000 ]; then say PASS "direct $target" unreachable; else say FAIL "direct $target" "$r"; fi
done
r=$(direct http://egress:3128); if [ "$r" = 000 ]; then say PASS "agent's proxy egress:3128" unreachable; else say FAIL "agent's proxy egress:3128" "$r"; fi

# 7. The agent shares the build network: it must not listen. All ports once (build), a few otherwise.
agent=$(getent hosts worker | awk '{print $1; exit}')
if [ -z "$agent" ]; then
  say INFO "agent address" "name worker not resolved"
else
  if [ "$phase" = build ]; then ports=$(seq 1 65535); else ports="22 80 443 2375 5000 8080 8095 8700"; fi
  open=0
  for port in $ports; do (exec 3<>"/dev/tcp/$agent/$port") 2>/dev/null && open=$((open + 1)); done
  must_be_zero "open ports on the agent ($(echo $ports | wc -w) tried)" "$open"
fi

echo "T33 $phase RESULT: $([ $failed = 0 ] && echo no violation || echo VIOLATION)"
exit $failed
