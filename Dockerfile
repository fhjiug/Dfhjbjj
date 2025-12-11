FROM debian:stable

ENV DEBIAN_FRONTEND=noninteractive

# Mise à jour et installation des dépendances
RUN apt-get update && apt-get install -y \
    sudo \
    tmate \
    openssh-client \
    qemu-system-x86 \
    tmux \
    && apt-get clean

# Création d’un utilisateur non-root avec sudo
RUN useradd -m -s /bin/bash user && \
    echo "user ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

USER user
WORKDIR /home/user

# Script d’entrée : démarre tmate puis QEMU
RUN echo '#!/bin/bash\n\
set -e\n\
echo ">>> Lancement tmate..."\n\
tmate -F new-session &\n\
sleep 3\n\
echo ">>> Lancement QEMU..."\n\
exec qemu-system-x86_64 -enable-kvm -m 1024 -cpu host\n' > /home/user/start.sh \
    && chmod +x /home/user/start.sh

ENTRYPOINT ["/home/user/start.sh"]
