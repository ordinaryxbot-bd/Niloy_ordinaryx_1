#!/data/data/com.termux/files/usr/bin/bash

# ===============================
#   ORDINARYX – WEB RECON PRO
#   PASSWORD PROTECTED VERSION
# ===============================

clear

# -------- PASSWORD SYSTEM --------
correct_pass="niloy@ordinaryx"

echo -e "\e[1;31m=================================\e[0m"
echo -e "     🔐 ORDINARYX SECURED TOOL"
echo -e "\e[1;31m=================================\e[0m"
echo ""
read -p "Enter Password: " user_pass

if [[ "$user_pass" != "$correct_pass" ]]; then
    echo ""
    echo -e "\e[1;31m[✘] Wrong Password! Access Denied.\e[0m"
    exit
else
    echo -e "\e[1;32m[✓] Access Granted!\e[0m"
fi

# -------- BANNER --------
banner() {
    echo -e "\e[1;32m"
    figlet ORDINARYX
    echo -e "\e[0m"
    echo "Author : Niloy"
    echo "Version: PRO SAFE"
    echo "Legal Web Recon & SQL Detection Tool"
    echo ""
}

# -------- Package Installer --------
install_pkg() {
    pkg install -y $1 >/dev/null 2>&1
}

requirements() {
    echo "[*] Installing required packages..."
    install_pkg figlet
    install_pkg curl
    install_pkg wget
    install_pkg python
    install_pkg git
}

# ------- Subdomain Scan -------
subdomain_scan() {
    echo ""
    echo "[+] Subdomain Scan Running..."
    mkdir -p reports

    curl -s "https://crt.sh/?q=%25.$domain&output=json" | \
    grep -oP '"name_value":"\K[^"]+' | sort -u > reports/subdomains.txt

    echo "[+] Saved: reports/subdomains.txt"
}

# ------- Admin Panel Finder -------
admin_finder() {
    echo ""
    echo "[+] Admin Finder Running..."
    mkdir -p reports
    wordlist="/sdcard/admin-wordlist.txt"

    if [ ! -f "$wordlist" ]; then
        echo "admin
admin/login
wp-admin
cpanel
dashboard
controlpanel
adminpanel
" > $wordlist
    fi

    while read path; do
        check=$(curl -s -o /dev/null -w "%{http_code}" "https://$domain/$path")
        if [ $check -eq 200 ]; then
            echo "FOUND → https://$domain/$path" | tee -a reports/admin-panels.txt
        fi
    done < $wordlist
}

# ------- robots.txt & sitemap -------
robots_scan() {
    echo ""
    echo "[+] Checking robots.txt & sitemap.xml..."
    mkdir -p reports

    curl -s "https://$domain/robots.txt" > reports/robots.txt
    curl -s "https://$domain/sitemap.xml" > reports/sitemap.xml

    echo "[+] Saved robots.txt & sitemap.xml"
}

# ------- Directory Bruteforce -------
dir_bruteforce() {
    echo ""
    echo "[+] Directory Bruteforce (Safe Mode)"
    mkdir -p reports

    read -p "Wordlist path: " wordfile

    if [ ! -f "$wordfile" ]; then
        echo "Wordlist not found!"
        return
    fi

    while read dir; do
        code=$(curl -s -o /dev/null -w "%{http_code}" "https://$domain/$dir")
        if [ $code -eq 200 ]; then
            echo "FOUND → https://$domain/$dir" | tee -a reports/directories.txt
        fi
    done < $wordfile
}

# ------- SQL Injection Safe Detector -------
sql_scan() {
    echo ""
    echo "[+] Running SQL Injection Scan (Safe Mode)..."
    mkdir -p reports

    read -p "Full URL দিন (যেমন: https://site.com/page.php?id=1): " target

    echo "" > reports/sql-vuln.txt

    payload="' OR '1'='1"
    test_url="${target}${payload}"

    response=$(curl -s -L "$test_url")

    if echo "$response" | grep -qi "sql"; then
        echo "[✓] SQL Error Found!"
        echo "$target → POSSIBLE SQL VULN" | tee -a reports/sql-vuln.txt

    elif echo "$response" | grep -qi "error"; then
        echo "[✓] DB Error Found!"
        echo "$target → POSSIBLE SQL VULN" | tee -a reports/sql-vuln.txt

    elif echo "$response" | grep -qi "warning"; then
        echo "[✓] Warning indicates SQL issue!"
        echo "$target → POSSIBLE SQL VULN" | tee -a reports/sql-vuln.txt

    else
        echo "[X] No SQL signs found."
    fi

    echo "[+] Output: reports/sql-vuln.txt"
}

# ------- HTML REPORT -------
html_report() {
    echo ""
    echo "[+] Generating HTML report..."
    mkdir -p reports

    echo "<html><head><title>ORDINARYX Report</title></head><body>" > reports/report.html
    echo "<h1>Scan Report for $domain</h1>" >> reports/report.html

    echo "<h2>Subdomains</h2><pre>" >> reports/report.html
    cat reports/subdomains.txt >> reports/report.html
    echo "</pre>" >> reports/report.html

    echo "<h2>Admin Panels</h2><pre>" >> reports/report.html
    cat reports/admin-panels.txt >> reports/report.html
    echo "</pre>" >> reports/report.html

    echo "<h2>Directories</h2><pre>" >> reports/report.html
    cat reports/directories.txt >> reports/report.html
    echo "</pre>" >> reports/report.html

    echo "<h2>SQL Injection</h2><pre>" >> reports/report.html
    cat reports/sql-vuln.txt >> reports/report.html
    echo "</pre>" >> reports/report.html

    echo "</body></html>" >> reports/report.html

    echo "[✓] Report saved: reports/report.html"
}

# ------- MENU -------
menu() {
    echo ""
    echo "1) Subdomain Scan"
    echo "2) Admin Panel Finder"
    echo "3) Robots.txt + Sitemap"
    echo "4) Directory Bruteforce"
    echo "5) Generate HTML Report"
    echo "6) SQL Injection Scan (Safe)"
    echo "0) Exit"
    echo ""
}

# ---------- START ----------
requirements
banner
read -p "Enter domain (example.com): " domain

while true; do
    menu
    read -p "Choose: " ch

    case $ch in
        1) subdomain_scan ;;
        2) admin_finder ;;
        3) robots_scan ;;
        4) dir_bruteforce ;;
        5) html_report ;;
        6) sql_scan ;;
        0) exit ;;
        *) echo "Invalid" ;;
    esac
done