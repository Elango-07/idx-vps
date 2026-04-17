#!/usr/bin/env bash
# izuku4984 - One-Click IDX VPS Installer

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
echo "╔══════════════════════════════════════════╗"
echo "║    izuku4984 - FREE PERMANENT VPS        ║"
echo "║        Google IDX Edition                ║"
echo "╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${GREEN}[1]${NC} Getting root access..."
bash <(curl -fsSL https://raw.githubusercontent.com/izuku4984/idx-vps/main/real_vps_setup.sh)

echo -e "${GREEN}[2]${NC} Installing Kali Docker..."
bash <(curl -fsSL https://raw.githubusercontent.com/izuku4984/idx-vps/main/kali_docker_setup.sh)

echo -e "${GREEN}[3]${NC} Setting up 24/7 keep-alive..."
cat > /keep_alive.sh << 'EOF'
#!/usr/bin/env bash
while true; do
  # Keep processes running
  ps aux | grep -v grep | grep -q sshd || service ssh restart
  ps aux | grep -v grep | grep -q ngrok || ngrok tcp 22 --log=stdout &
  # Prevent timeout
  echo "[$(date)] VPS Alive" >> /var/log/vps_status.log
  sleep 300
done
EOF
chmod +x /keep_alive.sh
nohup /keep_alive.sh > /dev/null 2>&1 &

echo -e "${GREEN}[4]${NC} Finalizing..."
PUBLIC_IP=$(curl -s http://localhost:4040/api/tunnels | jq -r '.tunnels[0].public_url' 2>/dev/null || echo "NGROK_NOT_READY")

echo ""
echo "════════════════════════════════════════════"
echo "🎉 FREE VPS READY! Connect via:"
echo ""
echo "SSH: ${GREEN}ssh root@${PUBLIC_IP##*://}${NC}"
echo "Kali: ${GREEN}docker exec -it kali_full bash${NC}"
echo ""
echo "📦 Installed:"
echo "   ✓ Full Kali Linux with ALL tools"
echo "   ✓ Docker with persistence"
echo "   ✓ SSH with public access"
echo "   ✓ 24/7 auto-restart system"
echo ""
echo "⚠️  IMPORTANT: Keep IDX browser tab open!"
echo "   Use browser auto-refresh extension"
echo "════════════════════════════════════════════"
