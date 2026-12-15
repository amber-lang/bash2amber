#!/usr/bin/env bash
# Generate a systemd-style unit file and a crontab-style schedule from templates.

service=${SERVICE:-ledger}
user=svc
workdir=/opt/$service
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

gen_unit() {
	cat <<-EOF
	[Unit]
	Description=$service worker
	After=network.target

	[Service]
	User=$user
	WorkingDirectory=$workdir
	ExecStart=$workdir/bin/$service --workers $(nproc_fake)
	Restart=on-failure
	Environment="MODE=production"

	[Install]
	WantedBy=multi-user.target
	EOF
}

nproc_fake() { echo 4; }

gen_unit > "$out/$service.service"

{
    echo "# generated schedule"
    for h in 2 14; do
        printf '%02d 00 * * * %s run-%s\n' "$h" "$workdir/bin/$service" "$h"
    done
} > "$out/$service.cron"

cat "$out/$service.service"
echo ---
cat "$out/$service.cron"
echo ---
lines=$(wc -l < "$out/$service.service")
echo "unit lines: $lines"
grep -c '=' "$out/$service.service"
