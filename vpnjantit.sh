#!/bin/bash
# ===== مرحله نصب پیش‌نیازها =====
echo -e "\033[1;36m[INFO]\033[0m Checking & Installing dependencies..."
sleep 1

read -p "Do you want to run 'apt update && apt upgrade' before starting? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    pkg update -y && pkg upgrade -y
fi

# لیست پیش‌نیازها
PKGS=(curl git coreutils busybox grep dos2unix)

for pkg in "${PKGS[@]}"; do
    if ! command -v "$pkg" >/dev/null 2>&1; then
        echo -e "\033[1;33m[INSTALL]\033[0m Installing $pkg..."
        pkg install "$pkg" -y
    else
        echo -e "\033[1;32m[OK]\033[0m $pkg already installed."
    fi
done

echo -e "\033[1;36m[INFO]\033[0m All dependencies are ready."
sleep 1

# ===== حذف مشکل کاراکترهای ویندوزی در صورت وجود =====
dos2unix "$0" >/dev/null 2>&1

# ===== اسکریپت اصلی =====
COL_DOMAIN=30;COL_IP=20;COL_PING=10;SEPARATOR=" || ";C_RESET="\033[0m";C_HEADER="\033[1;36m";C_COUNTRY="\033[1;32m";C_SUCCESS="\033[1;33m";C_FAIL="\033[1;31m"
output_file="vpnjantit_domains.txt";ip_file="vpnjantit_ips.txt";temp_domains=".temp_domains.txt"

print_header(){
    printf "${C_HEADER}%-${COL_DOMAIN}s${SEPARATOR}%-${COL_IP}s${SEPARATOR}%-${COL_PING}s${C_RESET}\n" "Domain" "IP Address" "Ping (ms)"
    echo "$(printf '=%.0s' $(seq 1 $((COL_DOMAIN + COL_IP + COL_PING + 10))))"
}

countries=(argentina australia brazil canada france germany india indonesia japan malaysia netherlands singapore sweden turkey united-kingdom united-states united-arab-emirates vietnam ukraine thailand switzerland spain south-korea south-africa slovakia saudi-arabia russia romania qatar portugal poland philippines pakistan oman moldova mexico luxembourg latvia kuwait kazakhstan italy israel iraq ireland hungary hong-kong greece finland estonia egypt denmark czech-republic chile cambodia bulgaria bangladesh bahrain armenia)

stop_scan=false
trap 'echo -e "\n${C_FAIL}Scan interrupted by user!${C_RESET}"; stop_scan=true' SIGINT

> "$output_file"
> "$temp_domains"
echo "Starting VPN scan (${#countries[@]} locations)..."

scan_country(){
    local country="$1"
    domains=$(curl -s --max-time 10 "https://www.vpnjantit.com/free-ssh-$country" | grep -oE '[a-z0-9]+\.vpnjantit\.com' | grep -v 'www\.' | sort -u)
    echo -e "${C_COUNTRY}${country//-/ }:${C_RESET}" >> "$output_file"
    if [ -z "$domains" ]; then
        echo "  No servers" >> "$output_file"
    else
        echo "$domains" | tee -a "$output_file" >> "$temp_domains"
    fi
    $stop_scan && exit 0
}

export -f scan_country
export output_file temp_domains C_COUNTRY C_RESET stop_scan

printf "%s\n" "${countries[@]}" | xargs -n1 -P4 bash -c 'scan_country "$0"'
$stop_scan && echo "Proceeding with collected domains so far..."
echo -e "\nScan completed at $(date +'%F %T')"

read -p "Do you want to resolve domains to IP addresses? (y/n) " -n 1 -r
echo
[[ ! $REPLY =~ ^[Yy]$ ]] && echo "Exiting without DNS resolution" && exit 0

echo -e "\nResolving domains using Google's DNS API..."
> "$ip_file"
print_header

resolve_domain(){
    local domain="$1"
    response=$(curl -s "https://dns.google/resolve?name=$domain&type=A")
    ip=$(echo "$response" | grep -oE '"data":"[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+"' | head -1 | cut -d'"' -f4)
    if [ -n "$ip" ]; then
        echo "$domain $ip" >> "$ip_file"
        printf "%-${COL_DOMAIN}s${SEPARATOR}%-${COL_IP}s${SEPARATOR}%-${COL_PING}s\n" "$domain" "$ip" "N/A"
    else
        printf "%-${COL_DOMAIN}s${SEPARATOR}%-${COL_IP}s${SEPARATOR}%-${COL_PING}s\n" "$domain" "Resolution failed" "N/A"
    fi
}

export -f resolve_domain
export COL_DOMAIN COL_IP COL_PING SEPARATOR ip_file

sort -u "$temp_domains" | xargs -n1 -P8 bash -c 'resolve_domain "$0"'

while true; do
    if [ -s "$ip_file" ]; then
        read -p "Do you want to ping all resolved IPs? (y/n) " -n 1 -r
        echo
        [[ ! $REPLY =~ ^[Yy]$ ]] && break
        echo -e "\nPinging IP addresses (2 packets each)..."
        print_header
        ping_ip(){
            local domain="$1"
            local ip="$2"
            ping_result=$(ping -c 2 -W 2 -i 0.2 "$ip" 2>&1)
            if echo "$ping_result" | grep -q 'time='; then
                avg_ping=$(echo "$ping_result" | awk -F '/' 'END{print $5}' | cut -d '.' -f 1)
                ping_display="${avg_ping}ms"
                color="$C_SUCCESS"
            else
                ping_display="Timeout"
                color="$C_FAIL"
            fi
            printf "%-${COL_DOMAIN}s${SEPARATOR}%-${COL_IP}s${SEPARATOR}${color}%-${COL_PING}s${C_RESET}\n" "$domain" "$ip" "$ping_display"
        }
        export -f ping_ip
        export C_SUCCESS C_FAIL C_RESET COL_DOMAIN COL_IP COL_PING SEPARATOR
        while read -r domain ip; do
            bash -c "ping_ip '$domain' '$ip'"
        done < "$ip_file"
        echo -e "\nPing tests completed at $(date +'%F %T')"
    else
        echo "No resolvable domains available for ping testing"
        break
    fi
done

rm -f "$temp_domains"
