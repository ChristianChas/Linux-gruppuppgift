FROM ubuntu:24.04

# Installera socat
RUN apt-get update && \
    apt-get install -y socat && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Skapa data-mapp
RUN mkdir -p /data

# Kopiera skriptet
COPY socket-listener.sh /usr/local/bin/socket-listener.sh
RUN chmod +x /usr/local/bin/socket-listener.sh

# Port som lyssnas på
EXPOSE 9999

# Volym för persistent data
VOLUME /data

# Starta skriptet
ENTRYPOINT ["/usr/local/bin/socket-listener.sh"]
