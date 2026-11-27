# Diagnosing Simulated Network Failures

**What it is:** A project where I create network failures on purpose in Ubuntu and find which part broke: TCP/IP, DNS, port, TLS or HTTP.

**How it works:** `simulate_failures.sh` creates 5 failures (closed port, timeout, DNS error, bad certificate, HTTP 404/500) and saves the output in `logs/`. `diagnose.sh` checks each layer one by one (ping, dig, nc, openssl, curl) and shows which one fails.

**Run:** `./simulate_failures.sh` then `./diagnose.sh google.com 443`
