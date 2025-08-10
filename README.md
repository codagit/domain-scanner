1️⃣ Title and Description
# VPN Jantit Domain Scanner – Parallel & Interactive

A high-speed, parallelized, and interactive VPNJantit domain scanner for Termux and Linux.  
It collects free VPN server domains, allows stopping mid-scan, resolves them to IPs, and optionally pings them — all with colorful table output.

2️⃣ Features
## 🚀 Features
- **Parallel scanning** for faster results.
- **Mid-scan stop** (press `CTRL+C` to stop and keep already collected domains).
- **Colorful table output** for better readability.
- **Automatic dependency installation** (Termux-friendly).
- **Optional DNS resolution** (Google's DNS API).
- **Optional ping testing** (with average response time).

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
  - dos2unix

4️⃣ Installation and Usage

## 📥 Installation & Usage
### Quick one-liner:
```bash
bash <(curl -s https://raw.githubusercontent.com/codagit/scaner-vpnjantit/refs/heads/main/vpnjantit.sh)
```

Step-by-step:

# Download the script
curl -sL "https://raw.githubusercontent.com/USERNAME/REPO/main/vpnjantit.sh" -o vpnjantit.sh

# Make it executable
chmod +x vpnjantit.sh

# Ensure proper Unix line endings (just in case)
dos2unix vpnjantit.sh

# Run it
./vpnjantit.sh
