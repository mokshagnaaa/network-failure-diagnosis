#!/bin/bash
# Simulates 5 network failures and saves the output as evidence in logs/

echo "=== TASK 1: Closed port (TCP/Port) ===" | tee logs/1_closed_port.log
python3 -m http.server 8080 > /dev/null 2>&1 &
SERVER_PID=$!
sleep 2
echo "--- Port open ---" | tee -a logs/1_closed_port.log
curl -sI http://localhost:8080 | head -1 | tee -a logs/1_closed_port.log
kill $SERVER_PID
sleep 1
echo "--- Port closed ---" | tee -a logs/1_closed_port.log
curl -sS http://localhost:8080 2>&1 | tee -a logs/1_closed_port.log

echo "" ; echo "=== TASK 2: Blocked port / timeout (Firewall) ===" | tee logs/2_timeout.log
# 10.255.255.1 is a non-routable address, so packets get no reply (like a firewall DROP)
curl -sS -m 5 http://10.255.255.1 2>&1 | tee -a logs/2_timeout.log

echo "" ; echo "=== TASK 3: DNS failure ===" | tee logs/3_dns.log
curl -sS -m 5 http://nonexistent-domain-12345.com 2>&1 | tee -a logs/3_dns.log
dig +time=2 +tries=1 nonexistent-domain-12345.com | grep -E "status|ANSWER" | tee -a logs/3_dns.log
echo "--- Working DNS for comparison ---" | tee -a logs/3_dns.log
dig +short google.com | tee -a logs/3_dns.log

echo "" ; echo "=== TASK 4: TLS certificate failures ===" | tee logs/4_tls.log
echo "--- Expired certificate ---" | tee -a logs/4_tls.log
curl -sS -m 10 https://expired.badssl.com 2>&1 | head -3 | tee -a logs/4_tls.log
echo "--- Self-signed certificate ---" | tee -a logs/4_tls.log
curl -sS -m 10 https://self-signed.badssl.com 2>&1 | head -3 | tee -a logs/4_tls.log
echo "--- Wrong hostname ---" | tee -a logs/4_tls.log
curl -sS -m 10 https://wrong.host.badssl.com 2>&1 | head -3 | tee -a logs/4_tls.log

echo "" ; echo "=== TASK 5: HTTP errors ===" | tee logs/5_http.log
echo "--- 404 Not Found ---" | tee -a logs/5_http.log
curl -s -o /dev/null -w "Status: %{http_code}\n" https://httpbin.org/status/404 | tee -a logs/5_http.log
echo "--- 500 Server Error ---" | tee -a logs/5_http.log
curl -s -o /dev/null -w "Status: %{http_code}\n" https://httpbin.org/status/500 | tee -a logs/5_http.log
echo "--- 200 OK for comparison ---" | tee -a logs/5_http.log
curl -s -o /dev/null -w "Status: %{http_code}\n" https://httpbin.org/status/200 | tee -a logs/5_http.log

echo "" ; echo "Done. Evidence saved in logs/"
