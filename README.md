# Grupp 3 - Linux Gruppuppgift

## Team

- Christian
- Cebrail
- Baraa
- Marcus
- Said

## Beskrivning

Skript för automatisk konfiguration av en Ubuntu 24.04 server.

---

## Snabbstart

### Förutsättningar

- Ubuntu 24.04 (ren installation)
- Användaren har sudo-rättigheter
- Internetåtkomst

### Installation

```bash
git clone https://git.chas-lab.dev/Said/group3.git
cd group3
chmod +x sys-config.sh
./sys-config.sh
```

Scriptet kräver sudo-rättigheter och kommer fråga efter lösenord.

---

## Vad skriptet gör

### Användare och grupper

- Skapar användare: christian, cebrail, baraa, marcus, said
- Skapar grupp: grupp3
- Delad mapp: `/opt/grupp3`
- Sudo utan lösenord för gruppen

### System

- Uppdaterar alla paket
- Installerar och konfigurerar SSH (port 2222)
- Installerar firewalld
- Installerar Docker och Docker Compose

---

## SSH-access

SSH är konfigurerat på port 2222 och tillåter endast inloggning med SSH-nyckel (ej lösenord).

### För att logga in via SSH

1. Generera en SSH-nyckel på din dator:

   ```bash
   ssh-keygen -t ed25519
   ```

2. Be admin lägga till din publika nyckel (~/.ssh/id_ed25519.pub) i serverns ~/.ssh/authorized_keys
3. Anslut:

   ```bash
   ssh -p 2222 användarnamn@server-ip
   ```

### Första inloggning (lokal/console)

Användare loggar först in lokalt med sitt lösenord och tvingas byta det.

---

## Filer i repot

| Fil | Beskrivning |
|-----|-------------|
| sys-config.sh | Huvudskript för serverkonfiguration |
| socket-listener.sh | Skript som lyssnar på socket |
| socket-listener.service | Systemd service-fil |
| Dockerfile | Docker-image för socket-listener |
