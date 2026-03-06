#!/bin/bash
### Said och del 1-2

# Användare och grupp
USERS=("christian" "cebrail" "baraa" "marcus" "said")
GROUP_NAME="grupp3"
SHARED_DIR="/opt/grupp3"

# Skapa gruppen
echo "Skapar grupp: $GROUP_NAME"
sudo groupadd $GROUP_NAME

# Skapa varje användare
for username in "${USERS[@]}"; do
    echo "Skapar användare: $username"

    # Skapa användare och lägg till i gruppen
    sudo useradd -m -s /bin/bash "$username" 2>/dev/null
    sudo usermod -aG "$GROUP_NAME" "$username"

    # Fråga efter lösenord
    read -rs -p "Ange lösenord för $username: " password
    echo

    # Sätt lösenordet
    echo "$username:$password" | sudo chpasswd
done

# Skapa delad mapp med SGID
echo "Skapar delad mapp: $SHARED_DIR"
sudo mkdir -p "$SHARED_DIR"
sudo chown root:"$GROUP_NAME" "$SHARED_DIR"
sudo chmod 2770 "$SHARED_DIR"

# Sudo utan lösen
echo "Konfigurerar sudo utan lösenord för $GROUP_NAME"
echo "%${GROUP_NAME} ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/"$GROUP_NAME" > /dev/null
                                                # tee istället för > eftersom sudo behövs för att skriva till...
sudo chmod 440 /etc/sudoers.d/"$GROUP_NAME"

echo "Del 1 av 6 delar klar!"

#SYSTEMKONFIGURATION

SSH_PORT=2222
USERS=("christian" "cebrail" "baraa" "marcus" "said")

# Uppdatera system
echo "Uppdaterar system..."
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
     # inga onödiga avbrott för användarinmatning

# Installera SSH-server
echo "Installerar SSH-server..."
sudo apt-get install -y openssh-server

# Konfigurera SSH
echo "Konfigurerar SSH på port $SSH_PORT..."
# tee för att köra som root
sudo tee /etc/ssh/sshd_config.d/custom.conf > /dev/null << EOF
Port $SSH_PORT
PasswordAuthentication no
PubkeyAuthentication yes
AllowUsers ${USERS[*]}
PermitRootLogin no
EOF

# Starta om SSH
sudo systemctl restart ssh
sudo systemctl enable ssh

# Ta bort ufw
echo "Tar bort ufw..."
sudo systemctl stop ufw 2>/dev/null || true
sudo systemctl disable ufw 2>/dev/null || true
sudo apt-get remove -y ufw 2>/dev/null || true

# Installera firewalld
echo "Installerar firewalld..."
sudo apt-get install -y firewalld
sudo systemctl start firewalld
sudo systemctl enable firewalld

# Konfigurera brandvägg
echo "Konfigurerar brandvägg..."
sudo firewall-cmd --permanent --set-default-zone=drop
sudo firewall-cmd --permanent --zone=drop --add-port=${SSH_PORT}/tcp
sudo firewall-cmd --permanent --zone=drop --add-port=9999/tcp
sudo firewall-cmd --reload

echo "Del 2 klar!"

### Baraa och Cebrail

#Installation av Docker och Docker Compose

install_docker_official() {
 echo "Installerar Docker + Docker Compose från Dockers officiella repo."

 # Uppdatera paketlistan och installera beroenden
 sudo apt-get update
 sudo apt-get install -y ca-certificates curl gnupg lsb-release

 # Skapa katalog för APT keyrings
 sudo install -m 0755 -d /etc/apt/keyrings

 # Hämta Dockers GPG-nyckel och spara den lokalt
 curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
   sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

 # Gör nyckeln läsbar för APT
 sudo chmod a+r /etc/apt/keyrings/docker.gpg

 # Hämta Ubuntu-kodnamn
 local codename
 codename="$(lsb_release -cs)"

 # Lägg till Dockers officiella repository
 echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu ${codename} stable" | \
   sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

 # Uppdatera paketlistan igen och installera Docker
 sudo apt-get update
 sudo apt-get install -y \
   docker-ce docker-ce-cli containerd.io \
   docker-buildx-plugin docker-compose-plugin

 # Starta Docker nu och se till att den startar vid boot
 sudo systemctl enable --now containerd
 sudo systemctl enable --now docker

 # Vänta tills Docker är redo
 echo "Väntar på att Docker ska starta..."
 sleep 3
 sudo systemctl restart docker
 sleep 2

 # Lägg till alla gruppens användare i docker-gruppen
 echo "Lägger till gruppens användare i docker-gruppen"
 for u in "${USERS[@]}"; do
  sudo usermod -aG docker "$u"
 done

 echo "Docker-installation klar."
 echo "OBS: Användarna måste logga ut/in för att gruppändringen ska gälla"

}

### Said - Installera Docker först
install_docker_official

### Markus och Cristian - Docker service

# Bygg Docker-imagen från samma mapp som scriptet
echo "Bygger Docker-image..."
sudo docker build -t socket-listener:latest .

# Kopiera service-filen till systemd
echo "Installerar systemd-service..."
sudo cp socket-listener.service /etc/systemd/system/

# Ladda om systemd för att hitta nya filen
sudo systemctl daemon-reload

# Aktivera tjänsten (startar vid boot)
sudo systemctl enable socket-listener

# Starta tjänsten nu
sudo systemctl start socket-listener

echo "Allt klart!"

# Tvinga lösenordsbyte vid nästa inloggning (MÅSTE vara sist!)
echo "Tvingar lösenordsbyte vid nästa inloggning..."
for username in "${USERS[@]}"; do
    sudo chage -d 0 "$username"
done

echo "Installation klar!"
echo "Användare måste byta lösenord vid nästa inloggning."

