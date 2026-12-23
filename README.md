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

| | Feature |
|---|---|
| 🌐 | Manage your Cloudflare domains from Telegram |
| 🛠️ | Add, edit and delete DNS records |
| 📊 | Traffic analytics |
| ⚡ | Automatic DNS failover between your VPS nodes |
| 👑 | Admin panel, user list, ban and broadcast |
| 🔒 | Optional private mode |

---

## 🆕 1. Kuweka Kwenye VPS Mpya (Fresh Install kutoka GitHub)

> **Kama repo ni Private**, tengeneza SSH deploy key kwanza (amri ya `curl` ya public repo haitafanya kazi kwenye Private repo).

### A. Tengeneza Deploy Key (mara moja kwenye VPS mpya)
```bash
apt-get update -y && apt-get install -y git curl
ssh-keygen -t ed25519 -C "kabutiflare-vps-mpya" -f ~/.ssh/kabutiflare_deploy -N ""
cat ~/.ssh/kabutiflare_deploy.pub
```
Weka public key kwenye: **GitHub → `Kabut27/kabutiflare` → Settings → Deploy keys → Add deploy key** *(tiki Allow write access kama unataka auto-sync)*.

### B. Clone na deploy kwa amri moja
```bash
GIT_SSH_COMMAND="ssh -i ~/.ssh/kabutiflare_deploy -o IdentitiesOnly=yes" \
  git clone git@github.com:Kabut27/kabutiflare.git /opt/kabutiflare
cd /opt/kabutiflare
git config core.sshCommand "ssh -i /root/.ssh/kabutiflare_deploy -o IdentitiesOnly=yes"
sudo bash deploy.sh
```
*(Kama `.env` haipo, `deploy.sh` itafungua `install.sh` na kuuliza `BOT_TOKEN`, `ADMIN_ID`, na Cloudflare failover config, kisha kusakinisha Docker na kuwasha bot.)*

---

## ♻️ 2. Kuhamia VPS Mpya (Migration)

```bash
# 1. Kwenye VPS ya zamani (simamisha kwanza kama unahamisha single-node):
cd /opt/kabutiflare && docker compose down
scp -r /opt/kabutiflare/.env /opt/kabutiflare/data root@IP_YA_VPS_MPYA:/opt/kabutiflare/

# 2. Kwenye VPS mpya (baada ya git clone /opt/kabutiflare):
cd /opt/kabutiflare && sudo bash deploy.sh
```
*(Kama unatumia **HA Multi-Node**, usi-stop node ya zamani — badala yake mpe node mpya `NODE_ID` ya kipekee kwenye `.env` na futa `data/node-id`.)*

---

## ⚙️ Configuration (`env.example` → `.env`)

Edit `/opt/kabutiflare/.env`, then run `docker compose restart`.

| 🔑 Variable | 📝 Description |
|---|---|
| `BOT_TOKEN` | 🤖 Telegram bot token (from @BotFather) |
| `ADMIN_ID` | 👑 Your numeric Telegram ID |
| `PRIVATE_MODE` | 🔒 `true` = only allowed users |
| `CF_API_TOKEN` | ☁️ Cloudflare token: **Zone · DNS · Edit** |
| `CF_ZONE_ID` | 🌍 Zone used for failover |
| `CONFIG_RECORD_NAME` | 📌 Shared TXT record, e.g. `fail.example.com` |
| `NODE_ID` | 🖥️ Unique name for each VPS |

---

## 🖥️ Multiple Nodes (HA)

- ✅ Keep `BOT_TOKEN`, `ADMIN_ID`, `CF_API_TOKEN`, `CF_ZONE_ID`, `CONFIG_RECORD_NAME` **identical**
- ✅ Give each node a **unique** `NODE_ID`
- 👑 One node is elected **leader** and answers Telegram; the others stand by
- 🔁 If the leader goes down, another node takes over automatically

---

## 🔄 3. Ku-update & Amri za Kila Siku

```bash
cd /opt/kabutiflare
sudo bash deploy.sh              # Vuta GitHub + AST check + build + verify + auto-rollback
sudo bash deploy.sh --no-pull    # Deploy code iliyopo VPS bila kuvuta GitHub
docker compose logs -f --tail=50 # Logs za moja kwa moja
docker compose restart           # Restart bot
docker compose down              # Stop bot
```

### Logs za Two-Way GitHub Auto-Sync (kama umeweka timer)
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

---

## 🩺 Troubleshooting
- `Leader check failed` → Cloudflare token or zone ID is wrong or incomplete
- `409 Conflict` → another instance uses the same bot token without HA leader election
- Check logs: `cd /opt/kabutiflare && docker compose logs --tail 50`

> **Warning:** Never share your `.env` or tokens. If one leaks, regenerate it immediately.
