1️⃣ Title and Description
# VPN Jantit Domain Scanner – Parallel & Interactive

A high-speed, parallelized, and interactive VPNJantit domain scanner for Termux and Linux.  
It collects free VPN server domains, allows stopping mid-scan, resolves them to IPs, and optionally pings them — all with colorful table output.

---

2️⃣ Features
## 🚀 Features
- **Parallel scanning** for faster results.
- **Mid-scan stop** (press `CTRL+C` to stop and keep already collected domains).
- **Colorful table output** for better readability.
- **Automatic dependency installation** (Termux-friendly).
- **Optional DNS resolution** (Google's DNS API).
- **Optional ping testing** (with average response time).

---

3️⃣ Requirements
## 📦 Requirements
- Termux (Android) or any Linux distribution.
- Internet connection.
- No manual setup required — the script will install:
  - curl
  - git
  - coreutils
  - busybox
  - grep
  - dos2unixhttps
 
---

4️⃣ Installation and Usage

## 📥 Installation & Usage
### Quick one-liner:
```bash
bash <(curl -s https://raw.githubusercontent.com/codagit/scaner-vpnjantit/refs/heads/main/vpnjantit.sh)
```

## Step-by-step:

### Download the script
```bash
curl -sL "https://raw.githubusercontent.com/codagit/scaner-vpnjantit/refs/heads/main/vpnjantit.sh" -o vpnjantit.sh
```

# Make it executable
```bash
chmod +x vpnjantit.sh
```

# Ensure proper Unix line endings (just in case)
```bash
dos2unix vpnjantit.sh
```

# Run it
```bash
./vpnjantit.sh
```

---

5️⃣ How It Works

## ⚙️ How It Works
1. Installs all necessary dependencies automatically.
2. Starts scanning VPNJantit country pages in parallel.
3. Press `CTRL+C` any time to stop the scan and save collected domains.
4. Optionally resolve domains to IP addresses.
5. Optionally ping resolved IPs to check latency.
6. Displays results in a clean, colorful table.

---

6️⃣ Output Files

## 📂 Output Files
- `vpnjantit_domains.txt` → List of collected domains.
- `vpnjantit_ips.txt` → List of domains with their resolved IPs.

---

7️⃣ Example Output (Optional)

#
8️⃣ License

## 📜 License
This project is licensed under the MIT License — feel free to modify and share.


---
