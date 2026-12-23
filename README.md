<div align="center">

# ☁️ KabutiFlare ⚡

### Cloudflare Manager + 24/7 HA Auto-Failover — right inside Telegram

![Python](https://img.shields.io/badge/Python-3.11-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Ready-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Cloudflare](https://img.shields.io/badge/Cloudflare-API-F38020?style=for-the-badge&logo=cloudflare&logoColor=white)
![Telegram](https://img.shields.io/badge/Telegram-Bot-26A5E4?style=for-the-badge&logo=telegram&logoColor=white)
![HA](https://img.shields.io/badge/High%20Availability-Multi--Node-22C55E?style=for-the-badge)

**🌐 Domains · 🛠️ DNS · 📊 Analytics · 🔄 Auto-Failover**

</div>

---

## ✨ Features
- Manage Cloudflare domains, DNS records & traffic analytics from Telegram
- Automatic DNS failover between VPS nodes (HA multi-node)
- Admin panel, user list, ban, broadcast & optional private mode

---

## 🆕 1. Kuweka Kwenye VPS Mpya (Repo ni **Private**)

### A. Tengeneza SSH Deploy Key kwenye VPS mpya
```bash
apt-get update -y
apt-get install -y git curl openssh-client
mkdir -p ~/.ssh && chmod 700 ~/.ssh

ssh-keygen -t ed25519 \
  -C "kabutiflare-vps-mpya" \
  -f ~/.ssh/kabutiflare_deploy \
  -N ""

cat ~/.ssh/kabutiflare_deploy.pub
```
Nakili mstari wote (`ssh-ed25519 ...`) kisha weka kwenye GitHub:
1. Fungua: **https://github.com/Kabut27/kabutiflare/settings/keys**
2. Bonyeza **Add deploy key**
3. Title: `kabutiflare-vps-mpya`
4. Paste key kwenye kisanduku cha **Key**
5. Tiki **Allow write access** *(muhimu kwa auto-sync)*
6. Bonyeza **Add key**

### B. Clone na Deploy
```bash
ssh-keyscan github.com >> ~/.ssh/known_hosts

GIT_SSH_COMMAND="ssh -i ~/.ssh/kabutiflare_deploy -o IdentitiesOnly=yes" \
  git clone git@github.com:Kabut27/kabutiflare.git /opt/kabutiflare

cd /opt/kabutiflare
git config core.sshCommand \
  "ssh -i /root/.ssh/kabutiflare_deploy -o IdentitiesOnly=yes"

sudo bash deploy.sh
```
*(Kama `.env` haipo, `deploy.sh` itafungua `install.sh`, kuuliza `BOT_TOKEN`, `ADMIN_ID`, na Cloudflare failover config, kisha kuwasha Docker.)*

### C. Njia Mbadala: Private Repo kwa HTTPS + Token (bila SSH)
1. GitHub → **Settings → Developer settings → Personal access tokens → Fine-grained tokens → Generate new token**.
2. Chagua repo **`kabutiflare`** pekee → Permissions: **Contents = Read and write**.
3. Kwenye VPS:
```bash
git clone https://github.com/Kabut27/kabutiflare.git /opt/kabutiflare
# Username: Kabut27
# Password: <weka token yako>
cd /opt/kabutiflare && sudo bash deploy.sh
```

### D. Washa Two-Way GitHub Auto-Sync (kila dakika 2)
Baada ya hatua B (ukishatiki **Allow write access** kwenye Deploy Key):
```bash
cd /opt/kabutiflare
sudo bash setup_git_sync.sh
```

---

## ♻️ 2. Kuhamia VPS Mpya (Migration)

```bash
# 1. VPS ya zamani (simamisha kwanza kwa single-node):
cd /opt/kabutiflare && docker compose down
scp -r .env data root@IP_YA_VPS_MPYA:/opt/kabutiflare/

# 2. VPS mpya (baada ya git clone /opt/kabutiflare):
cd /opt/kabutiflare && sudo bash deploy.sh
```
*(Kwa **HA Multi-Node**, usi-stop node ya zamani — mpe node mpya `NODE_ID` ya kipekee kwenye `.env` na futa `data/node-id`.)*

---

## ⚙️ Configuration (`env.example` → `.env`)

| Variable | Description |
|---|---|
| `BOT_TOKEN` | Telegram bot token (from @BotFather) |
| `ADMIN_ID` | Your numeric Telegram ID |
| `PRIVATE_MODE` | `true` = only allowed users |
| `CF_API_TOKEN` | Cloudflare token: **Zone · DNS · Edit** |
| `CF_ZONE_ID` | Zone used for failover |
| `CONFIG_RECORD_NAME` | Shared TXT record, e.g. `fail.example.com` |
| `NODE_ID` | Unique name for each VPS |

---

## 🔄 3. Ku-update & Amri za Kila Siku
```bash
cd /opt/kabutiflare
sudo bash deploy.sh               # Pull + AST + build + verify + rollback
sudo bash deploy.sh --no-pull     # Deploy local bila pull
docker compose logs -f --tail=50  # Logs
docker compose restart            # Restart
docker compose down               # Stop
```

### Logs za Auto-Sync
```bash
journalctl -u kabutiflare-git-sync.service -n 30 --no-pager
systemctl status kabutiflare-git-sync.timer
```

---

## 🗑️ 4. Ku-uninstall KabutiFlare Pekee
```bash
systemctl disable --now kabutiflare-git-sync.timer 2>/dev/null || true
cd /opt/kabutiflare && docker compose down --rmi local --volumes --remove-orphans
rm -rf /opt/kabutiflare
```
