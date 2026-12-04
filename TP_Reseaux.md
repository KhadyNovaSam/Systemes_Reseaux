DGI-ESP / UCAD --- Licence 3 GLSI --- Année universitaire 2026-2027

**Rapport de Travaux Pratiques**

**Services Réseaux Avancés : l'accès distant**

TP 1 : Mise en place du protocole SSH

TP 2 : Configuration et utilisation de Remote Desktop Protocol (RDP)

TP 3 : Configuration et utilisation de VNC et noVNC

**Enseignant : Dr. GUEYE**

**Auteur : Khady Nova Sam**

**Sommaire**

**TP : Mise en place du protocole SSH** **3**

Introduction 4

Étape 1 : Installation de SSH 4

Étape 2 : Connexion SSH depuis le client Windows 5

Étape 3 : Configuration des clés SSH 7

Étape 4 : Tunnel SSH en ligne de commande 10

Résultats obtenus 16

Conclusion 16

**TP : Configuration et utilisation de Remote Desktop Protocol (RDP)**
**17**

Introduction 18

Étape 1 : Activer le Bureau à distance sur le serveur Windows 19

Étape 2 : Connexion depuis un client Windows 21

Étape 3 : Connexion depuis un client Linux 25

Étape 4 : Activer RDP sous VirtualBox 29

Sécurité et difficultés rencontrées 32

Résultats obtenus 33

Conclusion 33

**TP : Configuration et utilisation de VNC et noVNC** **34**

Introduction 35

Objectifs du TP 35

Environnement de travail 35

Étape 1 : Installation du serveur VNC 35

Étape 2 : Configuration et démarrage du serveur VNC 36

Étape 3 : Connexion depuis la machine cliente 37

Étape 4 : Sécurisation avec un tunnel SSH 39

Étape 5 : Installation de noVNC et de Websockify 41

Étape 6 : Lancement de noVNC et accès par le navigateur 42

Étape 7 : Sécurisation de noVNC avec un tunnel SSH 42

Étape 8 : Démarrage automatique des services 44

Étape 9 : Tests et vérification 47

Questions de réflexion 48

Sécurité et difficultés rencontrées 49

Résultats obtenus 49

Conclusion 49

DGI-ESP / UCAD --- Licence 3 GLSI --- Année universitaire 2026-2027

**Rapport de Travaux Pratiques**

# **TP : Mise en place du protocole SSH**

Installation du serveur SSH, connexion depuis un client, clés SSH et
tunnel SSH

**Cours : Services Réseaux Avancés**

**Enseignant : Dr. GUEYE**

**Auteur : Khady Nova Sam**

## **Introduction**

Le protocole SSH (Secure Shell) permet de se connecter à une machine
distante et de lui envoyer des commandes, avec des échanges chiffrés. Il
remplace les anciens outils comme Telnet, qui envoyaient les mots de
passe en clair.

Ce rapport présente la mise en place de SSH : l\'installation du
serveur, la connexion depuis un client Windows, la création de clés SSH,
leur envoi vers un client Linux et la création d\'un tunnel SSH pour
accéder à un serveur web.

### **Environnement de travail**

- Serveur : machine Debian (LinuxSam), adresse 192.168.1.135.

- Client 1 : PC Windows, adresse 192.168.1.124.

- Client 2 : machine Ubuntu Linux 24.04 (VM), adresse 192.168.1.141.

- Les trois machines sont sur le même réseau local.

## **Étape 1 : Installation de SSH**

### **1. Installer et démarrer le serveur**

Sur la machine Debian, le serveur SSH s\'installe avec les commandes
suivantes. Le service est activé au démarrage, puis lancé.

> sudo apt update
>
> sudo apt install openssh-server
>
> sudo systemctl enable ssh
>
> sudo systemctl start ssh

### **2. Vérifier le service**

La commande systemctl status ssh montre le service « active (running) »
et « enabled » : il est démarré et se lance à chaque démarrage de la
machine. Les messages indiquent « Server listening on port 22 ».

> sudo systemctl status ssh

![](media/image1.png){width="5.999998906386701in"
height="4.474442257217848in"}

### **3. Vérifier que le port 22 est ouvert**

La commande ss montre que le programme sshd écoute sur le port 22, en
IPv4 (0.0.0.0) et en IPv6.

> ss -tlnp \| grep :22

![](media/image2.png){width="6.0in" height="1.2741929133858267in"}

## **Étape 2 : Connexion SSH depuis le client Windows**

### **1. Trouver l\'adresse du serveur**

L\'adresse du serveur s\'obtient avec hostname -I : 192.168.1.135.

![](media/image7.png){width="6.0in" height="0.562004593175853in"}

### **2. Tester la communication**

Depuis PowerShell sur Windows, un ping vers le serveur réussit : 4
paquets envoyés, 4 reçus, 0 % de perte. Les deux machines communiquent.

![](media/image9.png){width="6.0in" height="3.157218941382327in"}

### **3. Se connecter**

La connexion se fait avec la commande ssh
nom_utilisateur@adresse_du_serveur. Après la saisie du mot de passe, le
message d\'accueil de Debian s\'affiche : le client Windows est connecté
au serveur.

> ssh khady@192.168.1.135

![](media/image10.png){width="6.0in" height="3.176100174978128in"}

## **Étape 3 : Configuration des clés SSH**

### **1. Générer la paire de clés**

Sur le serveur, on génère une paire de clés RSA de 3072 bits avec
ssh-keygen. La clé privée (id_rsa) reste secrète sur le serveur. La clé
publique (id_rsa.pub) peut être donnée aux autres machines. Ici, aucune
phrase secrète n\'est demandée (champ laissé vide).

> ssh-keygen -t rsa

![](media/image11.png){width="6.0in" height="4.145603674540682in"}

### **2. Vérifier la présence des fichiers**

La commande ls dans le dossier .ssh montre les deux fichiers : id_rsa et
id_rsa.pub.

> ls \~/.ssh

![](media/image12.png){width="6.0in" height="0.676327646544182in"}

### **3. Voir le contenu de la clé publique**

La commande cat affiche la clé publique, qui commence par ssh-rsa.
L\'affichage détaillé (ls -l) montre que la clé privée est protégée
(droits -rw\-\-\-\-\-\--, lecture seule par son propriétaire), alors que
la clé publique est lisible par tous.

> cat \~/.ssh/id_rsa.pub
>
> ls -l \~/.ssh

![](media/image13.png){width="6.0in" height="2.4870034995625545in"}

### **4. Copier la clé publique sur le client Linux**

Le client Linux a l\'adresse 192.168.1.141. On le vérifie d\'abord avec
hostname -I.

![](media/image14.png){width="6.0in" height="1.3587992125984252in"}

Depuis le serveur, la clé publique est envoyée dans le dossier /home du
client avec scp. À la première connexion, SSH demande de confirmer
l\'empreinte de la machine (réponse : yes), puis le mot de passe. Le
transfert affiche « 100 % ».

> scp \~/.ssh/id_rsa.pub khady@192.168.1.141:/home/khady/

![](media/image15.png){width="6.0in" height="1.7293635170603674in"}

### **5. Vérifier la présence de la clé sur le client**

Sur la machine cliente, la commande ls /home/khady montre le fichier
id_rsa.pub : la clé est bien arrivée.

![](media/image16.png){width="6.0in" height="1.7484875328083989in"}

### **6. Connexion sans mot de passe**

Copier le fichier ne suffit pas pour supprimer la demande du mot de
passe. Le contenu de la clé publique est ajouté au fichier
\~/.ssh/authorized_keys du compte sur la machine cliente, avec des
droits stricts.

> mkdir -p \~/.ssh
>
> chmod 700 \~/.ssh
>
> cat \~/id_rsa.pub \>\> \~/.ssh/authorized_keys
>
> chmod 600 \~/.ssh/authorized_keys

Depuis le serveur, dans la session root qui possède la clé privée, on se
connecte ensuite au client. Aucun mot de passe n\'est demandé : le
message d\'accueil d\'Ubuntu 24.04 s\'affiche directement.
L\'authentification par clé fonctionne.

> ssh khady@192.168.1.141

![](media/image17.png){width="6.0in" height="3.8371161417322837in"}

## **Étape 4 : Tunnel SSH en ligne de commande**

### **1. Le principe**

Un tunnel SSH fait passer un autre protocole (HTTP, FTP, MySQL) à
l\'intérieur d\'une connexion SSH. Les données sont chiffrées et
transitent par le port 22, qui est autorisé. Le client ouvre un port
local, et tout ce qui y arrive est envoyé au serveur par le tunnel.

### **2. Installer le serveur web**

Pour tester le tunnel, on installe le serveur Apache sur le serveur
Debian. Son statut est « active (running) ».

> sudo apt install apache2 -y
>
> sudo systemctl status apache2

![](media/image19.png){width="6.0in" height="4.114972659667542in"}

Sur le serveur lui-même, la page par défaut d\'Apache s\'affiche dans le
navigateur à l\'adresse http://localhost.

![](media/image20.png){width="6.0in" height="3.7002340332458443in"}

### **3. Créer le tunnel**

Depuis la machine Linux cliente, on crée le tunnel avec l\'option -L. Le
port local 1024 est relié au port 80 du serveur web de la machine
distante.

> ssh -L 1024:127.0.0.1:80 khady@192.168.1.135

Après la confirmation de l\'empreinte et la saisie du mot de passe, la
session SSH s\'ouvre. Elle doit rester ouverte tant que le tunnel est
utilisé.

![](media/image21.png){width="6.0in" height="3.2858858267716538in"}

### **4. Tester le tunnel avec le navigateur**

Sur le client, on ouvre un navigateur à l\'adresse
http://localhost:1024. La page « Apache2 Debian Default Page »
s\'affiche : elle vient du serveur Debian, à travers le tunnel SSH.

![](media/image22.png){width="6.0in" height="4.442747156605424in"}

Une première tentative a échoué à cause d\'une faute de frappe dans
l\'adresse (htpp au lieu de http). Le navigateur et la commande curl ont
refusé ce protocole inconnu. Après correction, la page s\'est affichée.

### **5. Test avec une base de données**

Le même principe s\'applique à une base de données. Le serveur MariaDB
est installé sur le serveur Debian, puis son service est vérifié : il
est « active (running) ».

> sudo apt install mariadb-server -y
>
> systemctl status mariadb

![](media/image23.png){width="6.0in" height="4.148054461942257in"}

Le port 3306 est à l\'écoute uniquement sur l\'adresse locale 127.0.0.1
du serveur. La base n\'est donc pas accessible directement depuis le
réseau : le tunnel est nécessaire.

> ss -tlnp \| grep 3306

![](media/image24.png){width="6.0in" height="0.7896773840769904in"}

Sur le serveur, une base tp_ssh, un utilisateur tpuser et une table de
test sont créés.

> sudo mysql
>
> CREATE DATABASE tp_ssh;
>
> CREATE USER \'tpuser\'@\'127.0.0.1\' IDENTIFIED BY \'Passer123\';
>
> GRANT ALL PRIVILEGES ON tp_ssh.\* TO \'tpuser\'@\'127.0.0.1\';
>
> FLUSH PRIVILEGES;
>
> USE tp_ssh;
>
> CREATE TABLE test (id INT, nom VARCHAR(20));
>
> INSERT INTO test VALUES (1, \'tunnel ssh\');

Sur le client Ubuntu, le client MariaDB est installé, puis un tunnel
relie le port local 3307 au port 3306 du serveur. La session SSH reste
ouverte.

> sudo apt install mariadb-client -y
>
> ssh -L 3307:127.0.0.1:3306 khady@192.168.1.135

![](media/image25.png){width="6.0in" height="4.2914796587926505in"}

Dans un deuxième terminal du client, on se connecte à la base par le
port local 3307. On utilise l\'adresse 127.0.0.1 et non localhost, pour
passer par le tunnel et non par le socket local. Le serveur affiché est
bien celui de la machine Debian (MariaDB 10.11.19 sur Debian 12), alors
que la commande est lancée depuis Ubuntu.

> mysql -h 127.0.0.1 -P 3307 -u tpuser -p

![](media/image26.png){width="6.0in" height="4.617099737532809in"}

Les commandes SHOW DATABASES et SELECT montrent la base tp_ssh et la
ligne de test (1, tunnel ssh) : les données de la base distante sont
lues à travers le tunnel SSH.

> SHOW DATABASES;
>
> SELECT \* FROM tp_ssh.test;

![](media/image27.png){width="6.0in" height="4.606356080489939in"}

## **Résultats obtenus**

- Le serveur SSH est installé, actif et à l\'écoute sur le port 22.

- Une connexion SSH est établie depuis le client Windows.

- Une paire de clés RSA est générée, la clé publique est envoyée sur le
  client Linux et la connexion se fait ensuite sans mot de passe.

- Un tunnel SSH est créé et la page du serveur Apache est affichée à
  travers le port local 1024.

- Un second tunnel donne accès à la base de données MariaDB du serveur à
  travers le port local 3307.

## **Conclusion**

Dans ce TP, le protocole SSH est installé et testé sur une machine
Debian. Les connexions sont réalisées depuis un client Windows et depuis
un client Linux. Les clés SSH sont créées, transférées et utilisées pour
une connexion sans mot de passe. Enfin, les tunnels SSH montrent qu\'un
protocole comme HTTP ou MySQL peut passer de façon chiffrée à travers
une connexion SSH.

SSH est donc un outil central pour l\'administration à distance : il
protège les mots de passe, permet de se passer d\'eux avec les clés et
sécurise d\'autres services grâce aux tunnels.

DGI-ESP / UCAD --- Licence 3 GLSI --- Année universitaire 2026-2027

**Rapport de Travaux Pratiques**

# **TP : Configuration et utilisation de Remote Desktop Protocol (RDP)**

Activation du Bureau à distance, connexion depuis un client Windows et
un client Linux, RDP sous VirtualBox

**Cours : Services Réseaux Avancés**

**Enseignant : Dr. GUEYE**

**Auteur : Khady Nova Sam**

## **Introduction**

Le Remote Desktop Protocol (RDP) est un protocole développé par
Microsoft qui permet d'ouvrir une session graphique sur un ordinateur
distant à travers un réseau. L'utilisateur voit le bureau de la machine
distante dans une fenêtre et peut utiliser le clavier et la souris comme
s'il était devant cette machine. Le protocole utilise par défaut le port
TCP 3389 et chiffre les échanges entre le client et le serveur.

Ce rapport présente la réalisation du TP « Configuration et utilisation
de Remote Desktop Protocol (RDP) » du module Services Réseaux Avancés.
Chaque étape de l'énoncé a été exécutée et illustrée par des captures
d'écran réalisées pendant la manipulation.

### **Objectifs du TP**

- Activer et configurer le service Bureau à distance sur un ordinateur
  Windows qui joue le rôle de serveur RDP.

- Autoriser des utilisateurs et vérifier que le pare-feu laisse passer
  le trafic RDP.

- Se connecter au serveur depuis un client Windows (outil « Connexion
  Bureau à distance »).

- Se connecter au serveur depuis un client Linux (Remmina).

- Activer le serveur RDP intégré de VirtualBox pour accéder à une
  machine virtuelle.

### **Schéma de principe**

Le schéma de l'énoncé résume le fonctionnement : un poste client
(Windows ou Linux) envoie une demande de connexion RDP sur le port TCP
3389 à travers le réseau local ou un VPN. Le serveur authentifie
l'utilisateur, chiffre la communication et ouvre une session distante
qui affiche le bureau complet.

![Capture d'écran
schema.png](media/f00f250cc645de67a1b350a4e1d35b757f39b152.png "schema.png"){width="4.895833333333333in"
height="2.8541666666666665in"}

### **Environnement de travail**

- **Serveur RDP :** PC Windows 11 Professionnel 26H2, nom du PC
  CHEIIIIIKH, adresse 192.168.1.241.

- **Client 1 :** deuxième PC Windows physique, adresse 192.168.1.124,
  avec l'outil « Connexion Bureau à distance » (mstsc). C'est aussi sur
  ce PC qu'est installé VirtualBox.

- **Client 2 :** machine virtuelle Ubuntu sous VirtualBox (hébergée sur
  le PC client), avec le client Remmina 1.4.43 (utilisateur khady).

- Les trois machines sont sur le même réseau local (192.168.1.0/24).

## **Étape 1 : Activer le Bureau à distance sur le serveur Windows**

### **1. Vérifier la version de Windows**

**Objectif :** vérifier que la machine serveur utilise une édition de
Windows capable d'héberger le service RDP.

La version Home de Windows ne peut pas servir de serveur RDP ; seules
les éditions Pro, Enterprise et Education le permettent. La vérification
se fait dans Paramètres \> Système \> Informations système (ou avec la
commande winver).

![Capture d'écran
s01.png](media/24373ac05924861652cf1693180ec076dd54be00.png "s01.png"){width="5.416666666666667in"
height="1.6666666666666667in"}

Le serveur utilise Windows 11 Professionnel, version 26H2, build
26300.9711, installé le 08/03/2026. Cette édition est compatible avec le
rôle de serveur RDP : le prérequis du TP est validé.

### **2. Activer le Bureau à distance**

**Objectif :** autoriser les connexions distantes vers cet ordinateur.

Les actions réalisées sont les suivantes :

1.  Ouvrir Paramètres, puis Système, puis Bureau à distance.

2.  Placer le commutateur « Bureau à distance » sur Activé.

3.  Confirmer dans la boîte de dialogue qui apparaît.

![Capture d'écran
s02.png](media/1b66c0b9804de59abb07fed4b98cf9ee2c96ee74.png "s02.png"){width="5.625in"
height="1.3333333333333333in"}

Quand le commutateur est activé, Windows démarre le service Services
Bureau à distance et ouvre l'écoute sur le port TCP 3389. Le « Nom du PC
» (CHEIIIIIKH) peut être utilisé par les clients à la place de l'adresse
IP.

### **3. Relever l'adresse IP du serveur**

L'adresse IP du serveur est nécessaire pour la connexion des clients.
Elle a été relevée avec la commande ipconfig dans l'invite de commandes.

![Capture d'écran
s03.png](media/e3bf49bb901322c63dc35655590463c1c81e4477.png "s03.png"){width="4.583333333333333in"
height="0.9791666666666666in"}

- Adresse IPv4 : 192.168.1.241

- Masque de sous-réseau : 255.255.255.0

- Passerelle par défaut : 192.168.1.1

- Nom du PC : CHEIIIIIKH

Le serveur est donc joignable à l'adresse 192.168.1.241 sur le réseau
local 192.168.1.0/24, derrière la passerelle 192.168.1.1.

### **4. Configurer l'accès des utilisateurs**

**Objectif :** vérifier quels comptes ont le droit de se connecter en
RDP.

Par défaut, seuls les membres du groupe Administrateurs peuvent se
connecter. Pour autoriser d'autres comptes, on clique sur « Utilisateurs
du Bureau à distance », puis sur Ajouter, on saisit le nom du compte et
on valide avec OK.

![Capture d'écran
s04.png](media/afd8f3b43fa5e25737e3c72982a31519a465e83c.png "s04.png"){width="3.4375in"
height="2.8020833333333335in"}

La fenêtre indique que le compte kadiyaas17@gmail.com a déjà un accès.
Les membres du groupe Administrateurs peuvent également se connecter
sans figurer dans la liste. Aucun ajout supplémentaire n'était
nécessaire.

### **5. Vérifier le pare-feu Windows**

**Objectif :** s'assurer que le pare-feu laisse passer le trafic RDP
entrant.

Le Pare-feu Windows Defender avec fonctions avancées de sécurité a été
ouvert avec la commande wf.msc (menu Exécuter, Windows + R). Dans «
Règles de trafic entrant », on contrôle les règles « Bureau à distance -
Mode utilisateur (TCP-In) » et « Bureau à distance - Mode utilisateur
(UDP-In) ». Leur état doit être Activé.

![Capture d'écran
s05.png](media/48cfe4fb49c246bc23ff0eb6d1d70777eb6ff120.png "s05.png"){width="4.166666666666667in"
height="1.09375in"}

Les règles TCP-In et UDP-In sont activées (coche verte). Le trafic RDP
est donc autorisé à traverser le pare-feu du serveur. Le protocole
utilise le TCP pour la connexion et l'UDP pour améliorer les
performances d'affichage.

## **Étape 2 : Connexion depuis un client Windows**

Cette étape a été réalisée sur le deuxième ordinateur Windows, qui joue
le rôle de client.

### **1. Ouvrir l'outil de connexion**

L'outil « Connexion Bureau à distance » est lancé avec Windows + R, puis
la commande mstsc. Dans le champ « Ordinateur », on saisit l'adresse IP
du serveur (192.168.1.241) ou son nom (CHEIIIIIKH).

![Capture d'écran
s09.png](media/8f2a40cedf8c9de330f24a462e2c49982f426eaf.png "s09.png"){width="3.9375in"
height="2.3958333333333335in"}

### **2. Consulter les options de connexion**

En cliquant sur « Afficher les options », on accède à plusieurs onglets
de paramètres. Les trois onglets demandés par le TP ont été examinés.

**Affichage.** Cet onglet règle la taille du bureau distant (ici 1920 ×
1080 pixels) et la profondeur de couleur (qualité optimale, 32 bits).
Une résolution et une couleur élevées donnent un meilleur confort visuel
mais demandent plus de bande passante.

![Capture d'écran
s06.png](media/52a34f1668de53b2a4966f955286d68e7fc9a2e0.png "s06.png"){width="3.3333333333333335in"
height="4.041666666666667in"}

**Ressources locales.** Cet onglet permet de partager avec la session
distante le son, le clavier, les imprimantes et le presse-papiers (cases
cochées ici). Le bouton « Autres... » donne accès aux lecteurs locaux,
ce qui permet de transférer des fichiers entre les deux machines.

![Capture d'écran
s07.png](media/f6ef442ddb64f8360e29ef564554aad4682b3fdc.png "s07.png"){width="3.3333333333333335in"
height="4.041666666666667in"}

**Expérience.** Cet onglet adapte la qualité de l'affichage à la vitesse
du réseau. L'option « Détecter automatiquement la qualité de la
connexion » est sélectionnée : Windows désactive alors les effets
coûteux (arrière-plan, animations, lissage des polices) si le réseau est
lent. La mise en cache des bitmaps et la reconnexion automatique sont
activées.

![Capture d'écran
s08.png](media/ecc82df76e45fadba9e89a70795876e81c2ee50b.png "s08.png"){width="3.3333333333333335in"
height="4.041666666666667in"}

### **3. Saisir les identifiants**

Après un clic sur « Connexion », Windows demande les identifiants d'un
compte autorisé sur le serveur. Lors du premier essai, la connexion a
échoué : Windows a affiché « Vos informations d'identification n'ont pas
fonctionné » et « La tentative d'ouverture de session a échoué ».

![Capture d'écran
s11.png](media/6021040ba00e3a9d470332624281bb0d12895460.png "s11.png"){width="3.125in"
height="3.7291666666666665in"}

Ce message prouve que le serveur répond et que le canal RDP est ouvert :
seul le couple identifiant / mot de passe était incorrect. Le compte
utilisé est un compte Microsoft
(MicrosoftAccount\\kadiyaas17@gmail.com). Pour un tel compte, il faut
saisir le mot de passe du compte Microsoft et non le code PIN de Windows
Hello, ce qui est une cause fréquente de ce refus. Après correction des
identifiants, la connexion a abouti.

### **4. Prendre le contrôle à distance**

Une fois authentifié, le bureau du serveur s'affiche dans une fenêtre
intitulée « 192.168.1.241 - Connexion Bureau à distance ». Le client
peut ouvrir les applications, parcourir les fichiers et modifier les
paramètres du serveur comme s'il était devant lui.

![Capture d'écran
s12.png](media/b50f53d2a7c29a752243a9d8f3a2287777a8bf84.png "s12.png"){width="5.0in"
height="3.6770833333333335in"}

La connexion RDP depuis le client Windows fonctionne. Le bureau, les
icônes et le fond d'écran du serveur (CHEIIIIIKH) sont bien visibles sur
le client.

## **Étape 3 : Connexion depuis un client Linux**

Cette étape a été réalisée dans la machine virtuelle Ubuntu exécutée
sous Oracle VirtualBox.

### **1. Installer le client Remmina**

Remmina est un client de bureau à distance libre pour Linux. Le module
remmina-plugin-rdp lui permet de gérer le protocole RDP. L'installation
se fait avec les commandes suivantes :

> sudo apt update
>
> sudo apt install remmina remmina-plugin-rdp
>
> remmina

![Capture d'écran
s14.png](media/d5b27ac43815115b1ffd1688587c6c078212b104.png "s14.png"){width="4.072916666666667in"
height="4.583333333333333in"}

La commande apt update actualise la liste des paquets disponibles, puis
apt install installe Remmina et son plugin. Le terminal indique que les
deux paquets sont « déjà à la version la plus récente » (1.4.43) : ils
étaient donc déjà présents sur la machine virtuelle. La commande remmina
lance ensuite l'application (les messages Gdk-CRITICAL et Gtk-WARNING
sont des avertissements d'affichage sans conséquence).

### **2. Créer et configurer la connexion**

Dans Remmina, on crée une nouvelle connexion avec les paramètres
suivants :

- Nom : Connexion rapide.

- Protocole : RDP - Remote Desktop Protocol.

- Serveur : 192.168.1.241.

- Nom d'utilisateur et mot de passe : identifiants du compte autorisé
  sur le serveur Windows.

![Capture d'écran
s16.png](media/a18f971c8a406464340a1a3616efb8ae1294f1a5.png "s16.png"){width="4.072916666666667in"
height="4.583333333333333in"}

Un clic sur « Enregistrer et se connecter » enregistre le profil puis
lance la connexion.

### **3. Tester la connexion**

Après authentification, Remmina ouvre une fenêtre qui affiche le bureau
Windows du serveur à l'intérieur de la machine virtuelle Ubuntu. On y
reconnaît les icônes du serveur (Corbeille, Roblox Studio, Discord,
TikTok LIVE Studio, Bandicam, Navigateur Opera, WPS Office, WPS PDF),
ainsi que la barre des tâches Windows avec la date du 26/11/2026.

![Capture d'écran
s17.png](media/9590cce16f4f680ada77db7ef7173dbd2882327d.png "s17.png"){width="4.072916666666667in"
height="4.583333333333333in"}

Pour tester l'interaction avec le serveur, nous avons ouvert ses
paramètres système depuis la session Remmina : la page Système \> Bureau
à distance du serveur s'affiche, avec le compte KHADIJA SAM. On peut
donc utiliser les applications et modifier les réglages du serveur
depuis le client Linux, comme si on était devant lui.

![Capture d'écran
s20.png](media/0c9614f7e01d674d52fd4859753c1cc96d549333.png "s20.png"){width="3.9583333333333335in"
height="4.583333333333333in"}

La connexion depuis le client Linux fonctionne. Cela montre que le
protocole RDP est indépendant du système du client : un poste Linux peut
piloter un serveur Windows. Remmina propose aussi des réglages de
qualité (résolution, profondeur de couleur) et des options d'affichage
(plein écran, mise à l'échelle) dans sa barre latérale et dans l'onglet
« Paramètres avancés » du profil.

## **Étape 4 : Activer RDP sous VirtualBox**

### **1. Configurer le bureau à distance de la machine virtuelle**

VirtualBox contient son propre serveur de bureau à distance, appelé VRDE
(VirtualBox Remote Desktop Extension), compatible avec les clients RDP.
Il permet d'accéder à l'écran d'une machine virtuelle depuis un autre
ordinateur sans passer par le système invité. Dans les paramètres de la
machine virtuelle, rubrique Affichage, onglet « Bureau à distance », on
active le serveur avec les réglages suivants :

![Capture d'écran
s19.png](media/52a85474cf5b83839c6324bf0c5bcd630db82505.png "s19.png"){width="4.583333333333333in"
height="2.9166666666666665in"}

- **Activer le serveur :** coché, ce qui démarre le serveur VRDE avec la
  machine virtuelle.

- **Server Port :** 3390. Le port 3389 est celui du Bureau à distance de
  Windows ; on choisit ici un autre port pour que les deux services ne
  se gênent pas.

- **Security Method :** TLS, qui chiffre la communication.

- **Authentication Method :** Aucune, c'est-à-dire aucun contrôle
  d'identité.

- **Authentication Timeout :** 5000 (délai d'authentification en
  millisecondes).

- **Multiple Connections :** coché, ce qui autorise plusieurs clients en
  même temps.

### **2. Démarrer la machine et relever l'adresse de l'hôte**

Après validation, on démarre la machine virtuelle. Pour s'y connecter,
il faut viser l'adresse IP de la machine physique qui héberge
VirtualBox, et non celle de la machine virtuelle. Cette adresse se
relève avec la commande ipconfig sur le PC qui héberge VirtualBox : ici,
192.168.1.124.

![Capture d'écran
s21.png](media/81008584bbc93943547185f8257463824708b081.png "s21.png"){width="4.791666666666667in"
height="1.0729166666666667in"}

### **3. Se connecter depuis l'autre PC**

Depuis l'autre PC Windows (celui du serveur RDP, 192.168.1.241), on
ouvre « Connexion Bureau à distance » (mstsc) et on saisit l'adresse de
l'hôte suivie du port choisi : 192.168.1.124:3390.

![Capture d'écran
s24.png](media/9e04c5834bb812c0c140c94ed90f50def40fba84.png "s24.png"){width="3.9583333333333335in"
height="2.3020833333333335in"}

### **4. Tester la connexion**

La connexion aboutit et l'écran de connexion d'Ubuntu s'affiche, avec le
compte Khady. VirtualBox ne demande pas de mot de passe (méthode
d'authentification « Aucune ») : c'est Ubuntu qui demande le mot de
passe de l'utilisateur.

![Capture d'écran
s23.png](media/803b939b3b20a15d16b719705a147897f37f858d.png "s23.png"){width="5.416666666666667in"
height="2.90625in"}

Après saisie du mot de passe, le bureau de la machine virtuelle
s'affiche dans la fenêtre « 192.168.1.124:3390 - Connexion Bureau à
distance ». Un terminal ouvert dans la VM (khady@VM) confirme que l'on
contrôle bien la machine virtuelle à distance.

![Capture d'écran
s22.png](media/a4dd56fcf08b8e17ed210988cafa48f552c547c8.png "s22.png"){width="5.416666666666667in"
height="2.9166666666666665in"}

### **5. Remarques de sécurité et de configuration**

- **Choix du port :** le port 3389 est déjà celui du service Bureau à
  distance de Windows. Si ce service est activé sur la machine hôte,
  VirtualBox ne peut pas écouter sur le même port. Le port 3390 a donc
  été choisi pour éviter tout conflit.

- **Authentification « Aucune » :** avec ce réglage, n'importe quel
  client du réseau peut afficher la machine virtuelle sans mot de passe.
  En dehors d'un test en laboratoire, il faut choisir une méthode
  d'authentification (Externe ou Invité).

- **Chiffrement :** la méthode TLS protège les données échangées et doit
  être conservée.

## **Sécurité et difficultés rencontrées**

### **Bonnes pratiques de sécurité**

- Réserver l'accès RDP aux comptes nécessaires (liste « Utilisateurs du
  Bureau à distance ») et utiliser des mots de passe robustes.

- Ne jamais exposer le port 3389 directement sur Internet : passer par
  un VPN ou une passerelle de bureau à distance.

- Garder le pare-feu actif et ne laisser ouvertes que les règles RDP
  utiles, de préférence sur le profil réseau privé.

- Garder Windows à jour pour corriger les failles du service RDP.

- Vérifier le certificat présenté par le serveur avant de l'accepter
  lors de la première connexion.

### **Difficultés rencontrées**

- **Échec de la première authentification :** identifiants refusés
  (compte Microsoft). Solution : ressaisir le mot de passe du compte
  Microsoft, puis relancer la connexion.

- **Avertissements Gdk-CRITICAL dans le terminal Linux :** messages
  d'affichage de Remmina lancé depuis le terminal ; ils n'empêchent pas
  son fonctionnement.

- **Mauvaise adresse lors du premier essai sur VirtualBox :** la
  connexion vers 192.168.1.241:3390 a échoué car ce PC (le serveur RDP)
  n'héberge pas la machine virtuelle. Solution : viser l'adresse du PC
  qui héberge VirtualBox, 192.168.1.124, avec le port 3390.

- **Choix du port de VirtualBox :** le serveur RDP de VirtualBox utilise
  par défaut le port 3389, comme le Bureau à distance de Windows. Le
  port 3390 a été choisi pour éviter tout conflit entre les deux.

## **Résultats obtenus**

- Windows 11 Professionnel est vérifié et le Bureau à distance est
  activé sur le serveur (192.168.1.241).

- L'utilisateur autorisé et les règles du pare-feu (TCP-In et UDP-In)
  sont vérifiés.

- La connexion RDP depuis le client Windows fonctionne et le bureau du
  serveur s'affiche.

- La connexion depuis la machine virtuelle Linux avec Remmina
  fonctionne.

- Le serveur RDP de VirtualBox est configuré (port 3390, TLS) et la
  connexion à la machine virtuelle depuis l'autre PC
  (192.168.1.124:3390) fonctionne.

## **Conclusion**

Ce TP a permis de mettre en place un accès distant à un ordinateur
Windows avec le protocole RDP. Nous avons vérifié que Windows 11
Professionnel peut servir de serveur, activé le Bureau à distance,
contrôlé les utilisateurs autorisés et les règles du pare-feu, puis
relevé l'adresse IP du serveur (192.168.1.241).

Les connexions ont été réussies depuis un client Windows (mstsc) et
depuis un client Linux (Remmina), ce qui confirme que RDP fonctionne
entre systèmes différents. Enfin, nous avons configuré le serveur RDP
intégré à VirtualBox (port 3390) et nous nous sommes connectés à la
machine virtuelle depuis l'autre PC Windows, en relevant les limites de
sécurité (authentification « Aucune ») et le choix d'un port différent
de 3389 (ici 3390) pour éviter un conflit.

RDP est un outil pratique pour l'administration et l'assistance à
distance, à condition de respecter les bonnes pratiques : comptes
limités, mots de passe forts, pare-feu actif, mises à jour et accès par
VPN plutôt que par exposition directe sur Internet.

DGI-ESP / UCAD --- Licence 3 GLSI --- Année universitaire 2026-2027

**Rapport de Travaux Pratiques**

# **TP : Configuration et utilisation de VNC et noVNC**

Serveur TigerVNC, connexion depuis un client Windows, tunnel SSH et
accès depuis un navigateur web

**Cours : Services Réseaux Avancés**

**Enseignant : Dr. GUEYE**

**Auteur : Khady Nova Sam**

## **Introduction**

VNC (Virtual Network Computing) est un système de prise de contrôle à
distance qui repose sur le protocole RFB (Remote Framebuffer). Le
serveur envoie l'image du bureau au client, et le client lui renvoie les
actions du clavier et de la souris. Un affichage VNC numéro N écoute par
défaut sur le port TCP 5900 + N.

noVNC est un client VNC écrit en HTML5 et JavaScript : il permet
d'utiliser un bureau distant depuis un simple navigateur web. Ce rapport
présente la mise en place d'un serveur TigerVNC avec le bureau XFCE, sa
sécurisation par un tunnel SSH, puis son accès avec noVNC.

## **Objectifs du TP**

- Installer et configurer un serveur VNC sur une machine Linux.

- Se connecter au serveur depuis une machine cliente avec un client VNC.

- Sécuriser la connexion VNC avec un tunnel SSH.

- Installer noVNC et Websockify pour accéder au bureau depuis un
  navigateur.

- Démarrer automatiquement les services et répondre aux questions de
  réflexion.

## **Environnement de travail**

- **Serveur :** machine virtuelle Ubuntu 24.04.5 LTS (Noble) sous
  VirtualBox, nom VM, adresse 192.168.1.141 (interface enp0s9).

- **Client :** PC Windows, adresse 192.168.1.124, avec PowerShell,
  TigerVNC Viewer et un navigateur web.

- **Utilisateurs :** khady (administration du serveur) et vncuser
  (session graphique VNC).

- **Logiciels :** TigerVNC, XFCE4, noVNC, Websockify et OpenSSH.

Les autres adresses de la machine virtuelle ne sont pas utilisées ici :
127.0.0.1 (boucle locale), 10.0.2.15 (réseau NAT) et 192.168.2.254
(réseau interne de VirtualBox).

## **Étape 1 : Installation du serveur VNC**

### **1. Mettre à jour la machine**

> sudo apt update && sudo apt upgrade -y

### **2. Installer TigerVNC et le bureau XFCE**

TigerVNC fournit le serveur VNC et XFCE un environnement de bureau
léger. Le paquet dbus-x11 a été ajouté pour le lancement de la session
graphique.

> sudo apt install tigervnc-standalone-server -y
>
> sudo apt install xfce4 xfce4-goodies dbus-x11 -y

### **3. Vérifier l'installation**

Les deux programmes ont été trouvés dans /usr/bin/vncserver et
/usr/bin/startxfce4.

> lsb_release -a
>
> ip a
>
> which vncserver
>
> which startxfce4

![](media/image28.png){width="5.6in" height="3.151878827646544in"}

![](media/image29.png){width="3.4in" height="0.7539129483814523in"}

## **Étape 2 : Configuration et démarrage du serveur VNC**

### **1. Mot de passe et fichier xstartup**

La commande vncpasswd définit le mot de passe VNC. Le fichier
\~/.vnc/xstartup indique le bureau à lancer et doit être exécutable.
L'énoncé propose la ligne « startxfce4 & » : avec le caractère &, le
script se termine aussitôt et la session risque de se fermer. XFCE est
donc lancé avec exec.

> vncpasswd
>
> nano \~/.vnc/xstartup
>
> chmod +x \~/.vnc/xstartup

### **2. Premier démarrage : affichage :1 occupé**

Le lancement de l'affichage :1 avec l'utilisateur khady a échoué : le
serveur X indiquait qu'un serveur était déjà actif sur cet affichage.

> khady@VM:\~\$ vncserver :1 -localhost no
>
> \_XSERVTransMakeAllCOTSServerListeners: server already running
>
> (EE) Cannot establish any listening sockets - Make sure an X server
>
> isn\'t already running(EE)

### **3. Démarrage sur l'affichage :2**

Le serveur a été lancé sur l'affichage :2, qui correspond au port 5902.
L'option -localhost no autorise, pour ce premier test, la connexion
depuis une autre machine.

> khady@VM:\~\$ vncserver :2 -localhost no
>
> New Xtigervnc server \'VM:2 (khady)\' on port 5902 for display :2.
>
> khady@VM:\~\$ ss -tlnp \| grep 5902
>
> LISTEN 0 5 0.0.0.0:5902 0.0.0.0:\*
> users:((\"Xtigervnc\",pid=8276,fd=9))
>
> LISTEN 0 5 \[::\]:5902 \[::\]:\*
> users:((\"Xtigervnc\",pid=8276,fd=10))

Le serveur écoute sur toutes les interfaces, en IPv4 et en IPv6. La
commande d'arrêt utilisée est vncserver -kill :2.

## **Étape 3 : Connexion depuis la machine cliente**

### **1. Tester la communication**

Depuis PowerShell sur le PC Windows, le test du port 5902 réussit.

> PS\> Test-NetConnection 192.168.1.141 -Port 5902
>
> ComputerName : 192.168.1.141
>
> RemoteAddress : 192.168.1.141
>
> RemotePort : 5902
>
> InterfaceAlias : Wi-Fi
>
> SourceAddress : 192.168.1.124
>
> TcpTestSucceeded : True

### **2. Erreur au lancement du client**

Au premier essai, TigerVNC a affiché une erreur de connexion entrante
(10048) : le client avait été lancé en mode écoute et le port d'écoute
était déjà utilisé. La solution est de fermer ces instances et de lancer
le client normal, « TigerVNC Viewer ».

![](media/image30.png){width="6.0in" height="0.9608694225721784in"}

### **3. Écran noir et utilisateur dédié**

La connexion à 192.168.1.141:2 a ensuite affiché un écran noir. Les
commandes who et ps ont montré que l'utilisateur khady avait déjà une
session GNOME ouverte sur la machine virtuelle, et que d'anciens
processus XFCE tournaient. La cause probable est un conflit entre ces
sessions. Un utilisateur réservé à VNC, vncuser, a donc été créé.

> vncserver -kill :2
>
> sudo adduser vncuser

La configuration a été faite dans une session SSH ouverte avec ce
compte, après définition de son mot de passe VNC (vncpasswd).

> ssh vncuser@192.168.1.141
>
> vncpasswd
>
> mkdir -p \~/.vnc
>
> cat \> \~/.vnc/xstartup \<\< \'EOF\'
>
> #!/bin/bash
>
> unset SESSION_MANAGER
>
> unset DBUS_SESSION_BUS_ADDRESS
>
> export XDG_SESSION_TYPE=x11
>
> export XDG_CURRENT_DESKTOP=XFCE
>
> \[ -r \$HOME/.Xresources \] && xrdb \$HOME/.Xresources
>
> exec dbus-run-session startxfce4
>
> EOF
>
> chmod +x \~/.vnc/xstartup
>
> vncserver :2 -localhost no

![](media/image31.png){width="5.2in" height="1.8980982064741907in"}

### **4. Tester la connexion**

Avec le compte vncuser, le bureau XFCE s'affiche dans la fenêtre « VM:2
(vncuser) - TigerVNC ». La connexion VNC fonctionne.

![](media/image32.png){width="4.4398140857392825in" height="5.0in"}

Un terminal ouvert dans ce bureau confirme que la session appartient à
vncuser (whoami) et qu'elle utilise l'affichage :2.0 (echo \$DISPLAY).
La commande ip a liste les interfaces réseau de la machine virtuelle.

![](media/image33.png){width="4.4in" height="4.955160761154856in"}

## **Étape 4 : Sécurisation avec un tunnel SSH**

### **1. Limiter VNC à la machine locale**

Une connexion VNC directe n'est pas correctement protégée. Le serveur
est relancé avec l'option -localhost yes : il n'accepte plus que les
connexions venant de la machine elle-même.

> vncserver -kill :2
>
> vncserver :2 -localhost yes
>
> ss -tln \| grep 5902

### **2. Créer le tunnel**

Sur le PC client, le port local 5902 est relié au port 5902 du serveur.
La fenêtre PowerShell doit rester ouverte.

> ssh -L 5902:localhost:5902 vncuser@192.168.1.141

![](media/image34.png){width="4.6in" height="3.9251345144356957in"}

### **3. Se connecter par le tunnel**

Dans TigerVNC Viewer, l'adresse à saisir est localhost::5902 (les deux
points doublés désignent un numéro de port).

![](media/image35.png){width="4.2in" height="1.6119936570428697in"}

La connexion établie à travers ce tunnel est vérifiée du côté du serveur
avec la commande ss et le journal SSH, présentés ci-après.

### **4. Vérifier le passage par SSH**

Sur le serveur, la commande ss montre la connexion SSH venant du client
(port 22) et la connexion à Xtigervnc faite uniquement en local par le
processus sshd.

![](media/image36.png){width="6.4in" height="0.7444510061242344in"}

Le trafic VNC circule donc sur le réseau à l'intérieur de la connexion
SSH, qui le chiffre.

Le journal du service SSH confirme l'authentification de vncuser depuis
le client 192.168.1.124 (port 59930, à 01:40:39), le même port que la
connexion visible avec ss.

![](media/image37.png){width="6.4in" height="2.2624781277340333in"}

Enfin, le test direct du port 5902 depuis le PC client échoue
(TcpTestSucceeded : False) alors que le ping réussit : le serveur VNC
n'est plus accessible directement depuis le réseau.

![](media/image38.png){width="4.6in" height="2.6886286089238847in"}

## **Étape 5 : Installation de noVNC et de Websockify**

noVNC est cloné depuis GitHub dans /opt. Websockify est installé avec
apt : sur Ubuntu 24.04, l'installation globale avec pip proposée par
l'énoncé est normalement refusée (externally-managed-environment).

> sudo apt install git -y
>
> cd /opt
>
> sudo git clone https://github.com/novnc/noVNC.git
>
> sudo apt install websockify -y

![](media/image39.png){width="4.8in" height="1.5197320647419073in"}

## **Étape 6 : Lancement de noVNC et accès par le navigateur**

noVNC est lancé et relié au serveur VNC local sur le port 5902. Il
écoute sur le port 6080.

> cd /opt/noVNC
>
> ./utils/novnc_proxy \--vnc localhost:5902 \--listen 6080

Depuis le PC client, à l'adresse http://192.168.1.141:6080/vnc.html, la
connexion avec le mot de passe VNC affiche le bureau de vncuser dans le
navigateur, ici avec un terminal ouvert. La mention « Non sécurisé »
rappelle que cet accès direct est en HTTP.

![](media/image40.png){width="4.355555555555555in" height="4.9in"}

## **Étape 7 : Sécurisation de noVNC avec un tunnel SSH**

noVNC est relancé pour n'écouter que sur la boucle locale, puis un
tunnel est créé depuis le client.

> \# Sur le serveur
>
> ./utils/novnc_proxy \--vnc localhost:5902 \--listen localhost:6080
>
> \# Sur le client
>
> ssh -L 6080:localhost:6080 vncuser@192.168.1.141
>
> \# Dans le navigateur du client
>
> http://localhost:6080/vnc.html

Le test direct du port 6080 depuis le client échoue (TcpTestSucceeded :
False) alors que le ping réussit : noVNC n'est plus accessible
directement depuis le réseau.

![](media/image41.png){width="3.9in" height="4.3875in"}

Le tunnel est ouvert avec le compte vncuser, puis la page de connexion
de noVNC s'affiche sur localhost.

![](media/image42.png){width="4.2in" height="3.29838145231846in"}

![](media/image43.png){width="3.7999989063867017in"
height="3.308141951006124in"}

## **Étape 8 : Démarrage automatique des services**

### **1. Service VNC**

Les lancements manuels sont arrêtés, puis un service systemd est créé
dans /etc/systemd/system/vnc-vncuser.service.

> \[Unit\]
>
> Description=Serveur TigerVNC (vncuser, :2)
>
> After=network.target
>
> \[Service\]
>
> Type=simple
>
> User=vncuser
>
> WorkingDirectory=/home/vncuser
>
> ExecStart=/usr/bin/vncserver :2 -localhost yes -fg
>
> ExecStop=/usr/bin/vncserver -kill :2
>
> Restart=on-failure
>
> RestartSec=5
>
> \[Install\]
>
> WantedBy=multi-user.target

### **2. Service noVNC**

Le second fichier est /etc/systemd/system/novnc.service.

> \[Unit\]
>
> Description=noVNC (port 6080)
>
> After=network.target vnc-vncuser.service
>
> Wants=vnc-vncuser.service
>
> \[Service\]
>
> Type=simple
>
> User=vncuser
>
> ExecStart=/opt/noVNC/utils/novnc_proxy \--vnc localhost:5902 \--listen
> localhost:6080
>
> Restart=on-failure
>
> RestartSec=5
>
> \[Install\]
>
> WantedBy=multi-user.target

### **3. Activer les services**

> sudo systemctl daemon-reload
>
> sudo systemctl enable \--now vnc-vncuser novnc
>
> sudo systemctl enable \--now ssh
>
> systemctl status vnc-vncuser novnc \--no-pager

Le service novnc est « enabled » et « active (running) ». La machine est
ensuite redémarrée avec sudo reboot, ce qui coupe la session SSH.

![](media/image44.png){width="4.088887795275591in" height="4.6in"}

### **4. Vérifier après le redémarrage**

Sans aucun lancement manuel, les deux services sont actifs. Les ports
5902 et 6080 écoutent uniquement sur les adresses locales.

![](media/image45.png){width="4.088887795275591in" height="4.6in"}

## **Étape 9 : Tests et vérification**

Après le redémarrage, le tunnel sur le port 6080 est ouvert et le bureau
s'affiche dans le navigateur à l'adresse http://localhost:6080/vnc.html.
La commande whoami, saisie dans ce bureau, répond vncuser.

![](media/image46.png){width="4.4in" height="3.3115299650043744in"}

Le gestionnaire de fichiers (Thunar) s'ouvre aussi dans le bureau noVNC
et affiche le dossier personnel /home/vncuser.

![](media/image47.png){width="3.988303805774278in" height="4.4in"}

## **Questions de réflexion**

### **1. Quelle est l'utilité de Websockify dans l'architecture de noVNC ?**

Un navigateur ne peut pas ouvrir une connexion TCP brute vers un serveur
VNC. noVNC communique donc en WebSocket, et Websockify sert de
passerelle entre WebSocket et TCP. Dans ce TP, il sert aussi les pages
web de noVNC. Websockify ne chiffre pas à lui seul : il faut configurer
TLS ou utiliser un tunnel SSH.

**Chaîne de communication :** navigateur → tunnel SSH → Websockify
(6080) → TigerVNC (5902) → XFCE.

### **2. Quelles sont les différences entre noVNC et les clients VNC standards ?**

  ------------------------------------------------------------------------
  **Critère**        **noVNC**                  **Client natif (TigerVNC,
                                                RealVNC)**
  ------------------ -------------------------- --------------------------
  Installation sur   Un navigateur suffit       Logiciel à installer
  le client                                     

  Transport          RFB sur WebSocket          RFB sur TCP

  Côté serveur       Websockify nécessaire (ou  Serveur VNC seul
                     WebSocket intégré au       
                     serveur)                   

  Technologie        HTML5 et JavaScript        Application propre au
                                                système
  ------------------------------------------------------------------------

### **3. Avantages et inconvénients de noVNC par rapport à une application native**

  -----------------------------------------------------------------------
  **Avantages**                       **Inconvénients**
  ----------------------------------- -----------------------------------
  Aucun client VNC à installer        Composant supplémentaire à
                                      installer et maintenir

  Multiplateforme (PC, tablette,      Performances souvent un peu
  téléphone)                          inférieures

  Intégrable dans un portail web      Certains raccourcis clavier
                                      interceptés par le navigateur

  Utilisable avec HTTPS et un proxy   Risqué s'il est exposé sans
  inverse                             chiffrement ni contrôle d'accès
  -----------------------------------------------------------------------

Le tunnel SSH utilisé ici demande tout de même un client SSH sur le
poste. Pour un accès sans aucune installation, il faudrait utiliser
HTTPS.

## **Sécurité et difficultés rencontrées**

### **Bonnes pratiques de sécurité**

- Ne pas exposer les ports VNC (590x) et noVNC (6080) sur le réseau :
  les limiter à localhost.

- Passer par un tunnel SSH ou un VPN.

- Utiliser un compte dédié sans droits d'administration et des mots de
  passe robustes.

- Garder le système et les logiciels à jour.

### **Difficultés rencontrées**

- **Échec de vncserver :1 :** affichage déjà occupé. Solution : utiliser
  l'affichage :2 (port 5902).

- **Erreur 10048 de TigerVNC :** client lancé en mode écoute. Solution :
  lancer le client normal.

- **Écran noir :** conflit probable avec la session GNOME de khady.
  Solution : créer l'utilisateur vncuser.

- **systemctl tapé dans PowerShell :** après le redémarrage, la commande
  a été saisie sur le PC Windows. Solution : se reconnecter à la VM en
  SSH.

## **Résultats obtenus**

- TigerVNC et XFCE sont installés sur le serveur Ubuntu.

- La connexion VNC depuis le client Windows fonctionne avec
  l'utilisateur vncuser.

- La connexion à Xtigervnc à travers un tunnel SSH est constatée sur le
  serveur.

- noVNC permet de contrôler le bureau depuis un navigateur (terminal et
  gestionnaire de fichiers testés).

- Les ports 5902 et 6080 ne sont plus accessibles directement depuis le
  réseau.

- Les services VNC et noVNC démarrent automatiquement après un
  redémarrage.

- Après le redémarrage, le bureau reste accessible avec noVNC à travers
  le tunnel SSH.

## **Conclusion**

Ce TP a permis de mettre en place un contrôle à distance d'une machine
Linux avec TigerVNC, depuis un client dédié puis depuis un navigateur
grâce à noVNC et Websockify. Les difficultés rencontrées ont montré
l'importance de lire les journaux et de bien gérer les sessions
graphiques.

Le tunnel SSH, déjà étudié dans le premier TP, permet de limiter VNC et
noVNC à la machine locale tout en les utilisant à distance de façon
chiffrée. Avec les services systemd, la solution reste disponible après
un redémarrage.
