#!/usr/bin/env bash
# izuku4984 - Complete Kali Linux in Docker

echo "[+] Pulling Kali Linux image..."
docker pull kalilinux/kali-rolling

echo "[+] Creating persistent Kali container..."
docker run -d \
  --name kali_full \
  --privileged \
  --network host \
  --restart always \
  -v /kali_data:/root \
  kalilinux/kali-rolling \
  /bin/bash -c "tail -f /dev/null"

echo "[+] Installing ALL Kali tools..."
docker exec kali_full bash -c "
  apt-get update && apt-get full-upgrade -y
  apt-get install -y kali-linux-everything
  apt-get install -y kali-tools-top10
  apt-get install -y metasploit-framework
  apt-get install -y burpsuite
  apt-get install -y sqlmap
  apt-get install -y john
  apt-get install -y hashcat
  apt-get install -y aircrack-ng
  apt-get install -y wireshark
  apt-get install -y hydra
  apt-get install -y nmap
  apt-get install -y gobuster
  apt-get install -y dirb
"

echo "[+] Creating SSH access to Kali container..."
docker exec kali_full bash -c "
  apt-get install -y openssh-server
  echo 'root:kali123' | chpasswd
  sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
  service ssh start
"

echo "[+] Kali Container Info:"
echo "    Access: docker exec -it kali_full bash"
echo "    SSH: docker exec kali_full service ssh status"
echo "    Tools: All Kali Linux tools installed"
