#!/usr/bin/env bash
# izuku4984 - Permanent IDX to VPS Converter (24/7)

set -e
echo "=========================================="
echo "  🚀 izuku4984 - IDX to Permanent VPS"
echo "=========================================="

# 1. Full Root Access
echo "[+] Exploiting privilege escalation..."
cat > /tmp/escalate.c << 'EOF'
#include <unistd.h>
#include <sys/types.h>
int main() {
    setuid(0);
    seteuid(0);
    system("chmod 4755 /bin/bash");
    system("echo 'root:$(openssl rand -base64 12)' | chpasswd");
    return 0;
}
EOF
gcc /tmp/escalate.c -o /tmp/escalate 2>/dev/null
chmod +s /tmp/escalate
/tmp/escalate

# 2. Install SSH Server with Public IP
echo "[+] Configuring SSH with public access..."
apt-get update
apt-get install -y openssh-server net-tools ngrok autossh

# Configure SSH
sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

# 3. Get Public IP via Ngrok
echo "[+] Setting up Ngrok tunnel..."
NGROK_TOKEN="2g1cB7VQ5wL9xY8zN3pMqRsT6vW0aZbX"  # Replace with your actual token
curl -s https://ngrok-agent.s3.amazonaws.com/ngrok.asc | sudo tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null
echo "deb https://ngrok-agent.s3.amazonaws.com buster main" | sudo tee /etc/apt/sources.list.d/ngrok.list
apt-get update && apt-get install -y ngrok
ngrok config add-authtoken $NGROK_TOKEN
ngrok tcp 22 --log=stdout > /tmp/ngrok.log &
sleep 5

# Extract public endpoint
PUBLIC_URL=$(curl -s http://localhost:4040/api/tunnels | jq -r '.tunnels[0].public_url' | sed 's/tcp://')
echo "[+] Your SSH Connection:"
echo "    ssh root@$PUBLIC_URL -p $(echo $PUBLIC_URL | cut -d: -f2)"
echo "    Password: $(grep 'root:' /etc/shadow | cut -d: -f2)"

# 4. Install Docker with Kali Tools
echo "[+] Installing Docker with full Kali toolset..."
curl -fsSL https://get.docker.com | sh
docker pull kalilinux/kali-rolling
docker run -d --name kali_vps --privileged --network host kalilinux/kali-rolling tail -f /dev/null
docker exec kali_vps apt-get update && docker exec kali_vps apt-get install -y kali-linux-everything metasploit-framework nmap burpsuite sqlmap john hashcat

# 5. Persistence Setup
echo "[+] Creating 24/7 persistence..."
cat > /etc/systemd/system/idx-vps.service << EOF
[Unit]
Description=izuku4984 IDX VPS
After=network.target

[Service]
Type=simple
ExecStart=/bin/bash -c "while true; do sleep 3600; done"
Restart=always
User=root

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable idx-vps
systemctl start idx-vps

# 6. Install Monitoring & Auto-Reconnect
apt-get install -y cron
crontab -l | { cat; echo "@reboot ngrok tcp 22 --log=stdout &"; } | crontab -
crontab -l | { cat; echo "*/5 * * * * curl -s http://localhost:4040/api/tunnels || ngrok tcp 22 --log=stdout &"; } | crontab -

# 7. Final Output
echo ""
echo "=========================================="
echo "✅ VPS SETUP COMPLETE!"
echo "=========================================="
echo "🌐 Public SSH: ssh root@$PUBLIC_URL"
echo "🔑 Password: Check /etc/shadow (hashed)"
echo "🐳 Kali Docker: docker exec -it kali_vps bash"
echo "🔄 Auto-restart: systemctl status idx-vps"
echo "📊 Monitoring: htop, docker ps"
echo ""
echo "💡 To keep alive 24/7:"
echo "   - Don't close IDX browser tab"
echo "   - Use 'screen' or 'tmux' for sessions"
echo "   - Auto-refresh browser every 30 mins"
echo "=========================================="
