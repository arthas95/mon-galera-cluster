# MySQL Galera Cluster + VRRP (Keepalived) — Docker

Image custom Docker intégrant MySQL Galera Cluster et Keepalived (VRRP) pour la haute disponibilité avec IP virtuelle flottante.

## Image Docker Hub



## Architecture


                IP Virtuelle : 172.18.0.100
                       ↓
    ┌──────────────────────────────────┐
    │         Réseau Docker Bridge      │
    │                                  │
┌───┴───┐       ┌───────┐       ┌──────┴──┐
│  db01 │       │  db02 │       │  db03   │
│MASTER │◄─────►│BACKUP │◄─────►│ BACKUP  │
│ p=100 │       │ p=90  │       │  p=80   │
└───────┘       └───────┘       └─────────┘
Galera multi-master — réplication synchrone


## Prérequis

- Docker + Docker Compose
- Accès réseau entre les nodes

## Démarrage rapide

```bash
git clone <repo>
cd mon-galera
cp .env.example .env  # Remplir les variables
docker compose up -d

Variables d'environnement
MySQL (commun à tous les nodes)
Variable	Description	Exemple
MYSQL_ROOT_PASSWORD	Mot de passe root MySQL	root123
MYSQL_DATABASE	Base de données créée au démarrage	wordpress
MYSQL_USER	Utilisateur applicatif	appuser
MYSQL_PASSWORD	Mot de passe utilisateur applicatif	apppass123

Galera (par node)
Variable	Description	db01	db02	db03
WSREP_NODE_ADDRESS	Nom DNS du node	db01	db02	db03
WSREP_JOIN	Nodes à rejoindre	(vide)	db01,db03	db01,db02
Important : WSREP_JOIN vide sur db01 = il bootstrap le cluster automatiquement.

VRRP / Keepalived (par node)
Variable	Description	db01	db02	db03
VRRP_ROLE	Rôle VRRP	MASTER	BACKUP	BACKUP
VRRP_INTERFACE	Interface réseau	eth0	eth0	eth0
VRRP_VIRTUAL_IP	IP virtuelle flottante	172.18.0.100	172.18.0.100	172.18.0.100
VRRP_ROUTER_ID	ID du groupe VRRP	1	1	1
VRRP_PRIORITY	Priorité (plus haut = MASTER)	100	90	80
VRRP_PASSWORD	Mot de passe authentification VRRP	changeme	changeme	changeme
Fichier .env
text
MYSQL_ROOT_PASSWORD=root123
MYSQL_DATABASE=wordpress
MYSQL_USER=appuser
MYSQL_PASSWORD=apppass123
Capabilities réseau requises
Keepalived nécessite des permissions réseau spéciales sur chaque node :

text
cap_add:
  - NET_ADMIN      # Ajouter/supprimer l'IP virtuelle
  - NET_BROADCAST  # Envoyer paquets multicast VRRP
  - NET_RAW        # Sockets raw pour protocole VRRP (IP 112)
Vérification du cluster
bash
# État du cluster Galera
docker exec -it db01 mysql -uroot -p${MYSQL_ROOT_PASSWORD} -e \
  "SHOW STATUS LIKE 'wsrep_cluster_size'; SHOW STATUS LIKE 'wsrep_cluster_status';"

# Résultat attendu
# wsrep_cluster_size   | 3
# wsrep_cluster_status | Primary

# État Keepalived
docker exec -it db01 ps aux | grep keepalived

# IP virtuelle active
docker exec -it db01 ip a | grep 172.18.0.100
Failover VRRP
En cas de panne de db01 :

db02 détecte l'absence de db01 (advert_int: 1 seconde)

db02 prend l'IP virtuelle 172.18.0.100

Le trafic est redirigé automatiquement vers db02

Le cluster Galera continue avec 2 nodes

Build de l'image
bash
docker build -t adelsadek95/galera-vrrp:1.0 .
docker push adelsadek95/galera-vrrp:1.0
Structure du projet
text
mon-galera/
├── Dockerfile              # Image custom avec Keepalived
├── docker-entrypoint.sh    # Script de démarrage (Keepalived + MySQL)
├── keepalived.conf.tpl     # Template config VRRP
├── compose.yaml            # Orchestration des services
├── .env                    # Variables secrètes (ne pas commiter)
└── nginx/
    ├── default.conf        # Config Nginx reverse proxy
    ├── openwebui.crt       # Certificat SSL auto-signé
    └── openwebui.key       # Clé privée SSL
