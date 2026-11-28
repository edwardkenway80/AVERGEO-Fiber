DOSSIER D'ARCHITECTURE TECHNIQUE (DAT)

 Solution d’identification géographique pour supervision de la fibres optique
« région d’Alger -Boumerdes »

 Région Alger – Boumerdes | SONATRACH/TRC

Consultation N° 06/TRC/TLC/TEC/ETT/2026/INV

PRÉSENTATION GÉNÉRALE

Le présent **Dossier d'Architecture Technique (DAT)** constitue la réponse
technique à la consultation lancée par la Direction Télécommunications
TRC/DTLC de SONATRACH pour la conception, le développement et le déploiement
d'un **Système d'Information Géographique (SIG)** dédié à la gestion du
réseau de fibre optique sur les axes stratégiques **Alger – Boumerdes**
(350 km, 45 sites).

Ce document expose l'ensemble des choix techniques, architecturaux et
fonctionnels retenus pour la réalisation d'une plateforme **clé en main**,
parfaitement adaptée aux contraintes opérationnelles et sécuritaires de
SONATRACH.

UNE PLATEFORME SOUVERAINE ET SÉCURISÉE

La plateforme opère intégralement en environnement **Air-Gapped** (réseau
physiquement fermé, sans aucune connexion Internet). Cette architecture
garantit à SONATRACH :

- **Une souveraineté totale** sur ses données stratégiques de
  télécommunications.
- **Une immunité absolue** face aux cyberattaques et aux intrusions externes.
- **Une conformité stricte** avec les exigences de sécurité et de
  confidentialité de l'entreprise.
- **Une autonomie opérationnelle** complète, sans dépendance vis-à-vis de
  fournisseurs de services cloud.







OBJECTIFS DU DOCUMENT

Le présent DAT vise à :

1. **Décrire l'architecture matérielle et logicielle** de la plateforme,
   depuis les équipements physiques (serveur, pare-feu, commutateur, mur
   d'images) jusqu'à la pile applicative conteneurisée (hyperviseur, moteur
   cartographique, base de données spatiale).

2. **Présenter le modèle de données spatiales** et les schémas logiques qui
   structurent le référentiel unique du réseau de fibre optique de SONATRACH.

3. **Exposer les modules fonctionnels** couvrant l'intégralité des exigences
   du cahier des charges : inventaire des actifs, topologie du réseau,
   gestion des incidents et des ordres de travail, analyse OTDR, gestion de
   projets et de budgets, indicateurs de performance (KPI), prévision de
   capacité, demandes de raccordement, cartographie raster et synchronisation
   mobile sécurisée.

4. **Détailler les engagements** de formation, de maintenance et de support
   (garantie 12 mois, SLA).

STRUCTURE DU DOCUMENT

Ce document couvre **neuf chapitres complémentaires et interdépendants**,
organisés selon une logique cohérente et progressive :

 

Chaque chapitre constitue un **livrable technique autonome**, validé
contradictoirement avec les équipes SONATRACH/TRC selon les jalons définis
dans le planning contractuel.

ENGAGEMENT ET CONFIDENTIALITÉ

Le présent document est fourni exclusivement à **SONATRACH/TRC** pour
l'évaluation de l'offre technique dans le cadre de la consultation précitée.
Il contient des informations techniques et architecturales sensibles,
protégées par le droit d'auteur.

Toute reproduction, utilisation ou divulgation sans l'accord écrit du
soumissionnaire est strictement interdite.



**Le soumissionnaire s'engage à réaliser la plateforme conformément aux
spécifications décrites, dans le respect des délais et des standards de
qualité exigés par SONATRACH.**



Fait à Alger, le :……..

*Signature du soumissionnaire*










CHAPITRE 1 : ARCHITECTURE LOGICIELLE ET INFRASTRUCTURE SYSTÈME DE PRODUCTION
1.1 Stratégie d’Hébergement et Virtualisation d'Entreprise
Pour répondre aux exigences de haute disponibilité, de tolérance aux pannes matérielles et d'isolation des processus dans l'infrastructure de SONATRACH, le serveur physique unique du LOT 1 est configuré avec un Hyperviseur de Type-1 (Bare-Metal) de classe industrielle (Proxmox VE / VMware ESXi).
Cette couche d'abstraction matérielle permet d'isoler la couche applicative active (SIG) de la couche de résilience des données (Backup) à travers deux Machines Virtuelles (VMs) distinctes possédant des ressources matérielles fixes (vCPU et RAM dédiées, sans sur-allocation) :
1.	VM_SIG_PROD (Production Applicative) : Allocation de 70% des ressources CPU/RAM. Elle héberge le moteur de conteneurisation Docker et l'ensemble des micro-services du SIG.
2.	VM_BACKUP_PROD (Gestion de la Tolérance aux Pannes) : Allocation de 30% des ressources. Elle gère l'orchestration des clichés instantanés (Snapshots) et le transfert automatique vers le volume d'archivage interne de la VM de Backup.
1.2 Topologie Interne des Conteneurs de Production (Docker Compose Architecture)

Dans un environnement déconnecté (Air-Gapped), le déploiement applicatif par conteneurs garantit l'immutabilité du logiciel et élimine le problème des dépendances de paquets système manquants. L'ensemble des images Docker est empaqueté à l'avance sous forme de fichiers d'archives .tar chargés manuellement dans le référentiel local du serveur.

L'architecture s'articule autour d'une pile monolithique découpée en micro-services isolés au sein d'un sous-réseau virtuel Docker interne et hermétique (sig_production_net).

















Diagram 1 – Enterprise Production Architecture (Stack Interne Docker)

 
Fig 2 / Architecture Conteneurisée de la Plateforme SIG
1.3 Description Technique du Cycle d'Exécution des Requêtes
Lorsqu'un ingénieur de maintenance au niveau du centre de supervision d'Alger interagit avec la carte du réseau de fibres optiques (ex: exécution d'un calcul de chemin via pgRouting ou consultation de l'état d'un manchon de soudure) :
1.	L'application cliente (React.js s'exécutant dans le navigateur via l'affichage du Mur d'images 4×4) envoie une requête HTTP chiffrée au serveur.
2.	Le conteneur Nginx intercepte la requête, valide la structure du protocole et redirige le flux vers l'API GeoDjango.
3.	GeoDjango vérifie les privilèges d'accès de l'utilisateur (Rôle RBAC) et traduit l'action métier en une requête SQL spatiale optimisée.
4.	La requête est transmise au conteneur PostgreSQL 16 / PostGIS. Le calcul topologique s'exécute localement à l'aide des index de géométrie (GiST), sans aucun appel externe.
5.	Les données résultantes sont renvoyées sous format JSON/GeoJSON à l'application cliente pour un rendu cartographique fluide via la bibliothèque MapLibre GL JS, exploitant l'accélération matérielle des stations de travail.
1.4 Ségrégation Des Interfaces Et Répartition Des Rôles Fonctionnels (Arzew Vs NOC Alger)
Pour s'aligner parfaitement avec l'organisation structurelle de la Direction Télécommunications de SONATRACH TRC, la couche de présentation (Frontend React.js) implémente une ségrégation stricte des interfaces graphiques en fonction des profils d'habilitation (RBAC) validés par le noyau GeoDjango.
Cette dualité d'interface répond à une double exigence :
 
A. Interface de Haute Direction et d'Audit (Déploiement Console Arzew)
La console d'Arzew est configurée comme un outil d'aide à la décision macro-opérationnelle et de gouvernance informatique. Elle filtre les flux pour n'afficher que les indicateurs consolidés :
1. Super-Administration Globale
Cette fonctionnalité permet à la direction technique de :
•	Gérer le cycle de vie complet des comptes utilisateurs (création, modification, suspension, révocation).
•	Contrôler les accès par district et par wilaya, avec traçabilité des habilitations.
•	Consulter l'audit centralisé des journaux de sécurité (logs d'authentification, tentatives échouées, actions sensibles).
•	Appliquer des politiques de sécurité (ex: expiration des mots de passe, session timeout).
2. Tableaux de Bord Décisionnels (BI – Business Intelligence)
Une série de tableaux de bord analytiques permet à la direction de :
•	Analyser les indicateurs de performance (KPI) du réseau sur différentes périodes (mensuelle, trimestrielle, annuelle).
•	Visualiser les statistiques de récurrence des pannes par axe de transport (ex: axe Alger–Boumerdes, axe Rouiba–Réghaïa).
•	Suivre les temps moyens de rétablissement (MTTR) par type d'incident, par équipe, et par zone géographique.
•	Identifier les tendances (ex: augmentation des affaiblissements sur un tronçon spécifique).
3. Module de Validation Souveraine
Cette interface est dédiée au processus de récolement et de validation formelle des plans « As-Built » :
•	Les districts téléversent leurs plans (DWG, PDF, GeoJSON) après travaux terrain.
•	La direction technique examine les documents, compare avec les données existantes, et valide ou rejette la fusion.
•	Une fois validée, la mise à jour est intégrée définitivement dans le schéma de production global, avec traçabilité complète (qui a validé, quand, comment).
•	Les versions antérieures sont archivées dans sig_core.as_built_documents avec empreinte SHA-256, garantissant l'intégrité et la non-répudiation.
B. Interface Tactique Cinétique « War Room » (Déploiement NOC Alger)
Projetée en permanence sur le Mur d'images 4×4 du NOC d'Alger, cette console adopte une charte graphique industrielle à haut contraste (Dark Theme) optimisée pour la surveillance continue H24 et la gestion de crise :
1. Rendu Cartographique Temps Réel
L'affichage dynamique de l'état de l'infrastructure utilise un code couleur fluorescent appliqué aux géométries du réseau :
 
Ce rendu utilise la bibliothèque MapLibre GL JS avec accélération WebGL, assurant un affichage fluide à 60 FPS sur l'ensemble de la matrice vidéo.
2. Automatisme de Focus de Crise
Lors de la détection d'une rupture (par exemple sur l'axe Alger–Boumerdes), l'interface réagit instantanément :
1.	Zoom automatique immédiat sur le segment métrique défaillant, avec un niveau de détail adapté (affichage des chambres, joints et points kilométriques critiques).
2.	Affichage de l'emplacement exact de la chambre de tirage la plus proche, avec ses coordonnées GPS et sa fiche technique (type L1T/L2T, accès, photos).
3.	Liste des circuits logiques coupés : le système interroge automatiquement la fonction analyze_failure_impact pour identifier toutes les liaisons (SCADA, MPLS, VLAN, ETHERNET) impactées par la rupture.
4.	Ordre de mission d'urgence associé : un work order pré rempli est généré avec l'équipe assignée, la description des travaux, les consignes de sécurité, et l'heure d'intervention recommandée.
5.	Notification visuelle et sonore sur le mur d'images : un bandeau d'alerte s'affiche en haut de l'écran central, et l'équipe de permanence est immédiatement informée via l'interface.
3. Vue État des Équipes Terrain (disponibilité)
L'interface affiche également en temps réel la disponibilité des équipes de maintenance :
•	Statut des équipes (en intervention, disponible, en déplacement).
•	Localisation géographique des équipes mobiles (via remontée GPS des tablettes).
•	Temps estimé d'arrivée sur le site de l'incident, calculé en fonction de la distance et des conditions de circulation.
C. Coordination entre les deux consoles
 
 Intégration Technique avec le Backend
Les deux interfaces s'appuient sur la même API REST (GeoDjango) et la même base de données PostgreSQL/PostGIS. La différenciation des affichages est réalisée par :
•	Le profil RBAC de l'utilisateur connecté (rôle Superviseur_Central / Responsable_Region).
•	Des vues SQL optimisées (vw_dashboard_extended pour Arzew, vw_incidents_actifs pour NOC).
•	Le paramétrage du frontend qui adapte la disposition des widgets (plein écran cartographique pour NOC, tableaux de bord pour Arzew).

1.5 Avantages de l'Approche Architecturale Adoptée pour l'Environnement SONATRACH
•	Indépendance Totale (Souveraineté Numérique) : L'absence d'outils cloud ou d'orchestrateurs distants (exclusion de Kubernetes et des dépendances cloud) élimine tout risque d'arrêt du système en cas de coupure ou d'isolement du réseau d'entreprise.
•	Sécurité par Compartimentage (Isolation) : En cas de compromission d'un service (ex: anomalie logicielle sur le serveur cartographique GeoServer), le conteneur affecté est isolé et n'a aucun moyen d'altérer les fichiers systèmes de la base de données principale PostgreSQL grâce au cloisonnement strict des namespaces Docker.
•	Reproductibilité et Restauration Éclair (RTO minimal) : Le fichier de configuration docker-compose.yml centralise l'infrastructure logicielle complète. En cas de défaillance majeure de la machine virtuelle, la réinstallation complète de la pile applicative s'effectue en moins de 10 minutes par le déploiement du fichier de configuration et la restauration du volume de données.
1.6 Module De Supervision D'infrastructure Et Télémétrie (Grafana Multi-Zone)
Pour garantir l'étanchéité et la pérennité d'un système opérant en milieu Air-Gapped, la surveillance de la santé des serveurs physiques et virtuels est indispensable. Le conteneur Grafana remplit cette fonction stratégique :
-	Affichage Dédié : Une zone fixe et périphérique du Mur d'images 4x4 (par exemple, la matrice latérale droite) est réservée à l'affichage en continu du tableau de bord Grafana.
-	Métriques Hardware : Surveillance en temps réel de la charge des vCPU, de la saturation de la mémoire RAM de la VM de production, et des IOPS (opérations d'entrée/sortie) sur les disques SSD NVMe du serveur Rack 2U (Lot 1).
-	Santé de la Pile Logicielle : Monitoring de l'état des conteneurs Docker (Healthcheck), de la consommation de bande passante iSCSI/NFS vers le stockage NAS (Lot 2), et alertes visuelles immédiates en cas de dépassement des seuils critiques (ex: espace disque restant sur le NAS < 15%).
CHAPITRE 2 : ARCHITECTURE ET MODELISATION DES DONNEES SPATIALES :
2.1 Principes Fondamentaux de la Modélisation Topologique
La modélisation du réseau de fibre optique de SONATRACH au sein de la base de données PostgreSQL 14 / PostGIS repose sur un principe de découpage topologique strict en deux couches interconnectées :
1.	La Couche Physique (Infrastructures et Conduits) : Représente les objets géographiques réels positionnés sur le terrain (Chambres de tirage, Tranchées, Câbles, Manchons).
2.	La Couche Logique (Brins et Connexions) : Représente les éléments internes non géographiques (Tubes, Fils/Cores, Épissures, Circuits) reliés par des contraintes d'intégrité référentielle (Clés étrangères) et des triggers de validation.
Chaque entité spatiale utilise le système de coordonnées de référence national Nord Sahara / UTM zone 31N (SRID: 30791) ou WGS 84 (SRID: 4326) selon les standards de la division activité d'amont de SONATRACH, indexée via le moteur GiST (Generalized Search Tree) pour garantir des temps de réponse inférieurs à 50ms sur les requêtes spatiales d'intersection.
2.2 Implémentation du Schéma Relationnel de Production 
Pour garantir l'étanchéité des données dans l'environnement Air-Gapped, la base de données est segmentée en plusieurs schémas logiques organisés hiérarchiquement.

2.2.1 Schéma des Actifs Physiques (sig_assets)

Ce schéma gère l'ensemble des actifs physiques du réseau de fibre optique selon une modélisation à trois niveaux d'imbrication :

•	Câbles de fibre optique : Entité spatiale linéaire représentant le tracé géographique de chaque câble. Chaque câble est identifié par un code unique SONATRACH (ex: FO-ALGER-ARZEW-01) et enregistre ses caractéristiques techniques : type de fibre (G.652.D, G.655), nombre de brins (12, 24, 48, 96), longueur physique mesurée, fabricant, date de pose, et statut opérationnel (EN_SERVICE, EN_PANNE, RESERVE). Un index spatial optimise les requêtes géographiques sur le tracé des câbles.

•	Tubes : Sous-éléments internes du câble. Chaque tube est identifié par un numéro séquentiel et une couleur, et appartient exclusivement à un câble parent.

•	Brins (fils optiques) : Élément le plus fin de la hiérarchie. Chaque brin appartient à un tube, possède un numéro et une couleur, et son statut indique s'il est libre, occupé par un service, ou défectueux.

Cette hiérarchie (Câble → Tube → Brin) garantit une traçabilité granulaire de l'infrastructure physique depuis la liaison macro jusqu'au fil individuel.

2.2.2 Schéma des Jonctions et Épissures (sig_topology)

Ce schéma modélise les points de connexion et de raccordement entre les brins, constituant la topologie logique du réseau optique :

•	Chambres de tirage : Entités spatiales ponctuelles représentant les regards et chambres de raccordement. Chaque chambre est identifiée par un code unique, un type (L1T, L2T, L3T, L4T), ses coordonnées GPS précises, et la date de sa dernière inspection.

•	Boîtes de protection d'épissures (manchons) : Installées à l'intérieur des chambres, ces boîtes protègent les zones de soudure. Elles enregistrent leur capacité maximale de soudures et leur statut opérationnel.

•	Cassettes d'épissurage : Composants amovibles à l'intérieur des boîtes, organisant et protégeant les soudures individuelles.

•	Épissures (soudures) : Table matricielle établissant les liaisons physiques brin-à-brin. Chaque épissure relie un brin source à un brin destination au sein d'une cassette, enregistre l'atténuation mesurée au soudeur (ex: 0.02 dB), le type de soudure (FUSION ou MÉCANIQUE), et la date de réalisation. La contrainte d'unicité empêche qu'un même brin soit utilisé dans plusieurs soudures simultanément.

Cette architecture permet de reconstituer intégralement le chemin optique parcouru par un signal, depuis le brin d'origine jusqu'au brin de destination, en passant par toutes les chambres et épissures intermédiaires.
2.3 Cartographie de la Hiérarchie Matérielle du Réseau
Le diagramme suivant décrit l'arbre de dépendance implémenté dans PostgreSQL. Il démontre visuellement à la commission technique comment le système maintient l'intégrité de la structure physique d'un câble de fibre optique de SONATRACH.






Diagram 3 – Fiber Infrastructure Hierarchy

 
2.4 Matrice d'Épissurage et Topologie de Jonction (Splicing Matrix)
L'interconnexion physique entre les différents câbles au niveau des chambres de tirage est modélisée par une liaison logique point à point stricte (Brin Source ──► Brin Destination).
Diagram 4 – Fiber Splicing Architecture
 


2.5 Règles Métiers Automatisées par Triggers PL/pgSQL
Pour empêcher toute erreur humaine lors des levées de terrain (via l'ingestion des packages PWA), la base de données intègre des mécanismes de contrôle automatiques qui interdisent les incohérences physiques au moment même de la saisie
2.5.1 Contrôle d'Intégrité des Soudages
Avant d'enregistrer une nouvelle soudure entre deux brins optiques, le système exécute automatiquement une vérification en deux étapes :
1.	Vérification de disponibilité des brins : Le moteur de base de données s'assure qu'aucun des deux brins concernés n'est déjà engagé dans une autre soudure active ailleurs dans le réseau. Si l'un des brins est déjà utilisé, l'opération est immédiatement rejetée avec un message d'erreur explicite, empêchant ainsi les conflits de câblage.
2.	Mise à jour automatique du statut : Lorsqu'une soudure est validée, le système bascule automatiquement le statut des deux brins concernés de « LIBRE » à « OCCUPE ». Cette mise à jour est instantanée et ne nécessite aucune intervention manuelle de l'opérateur terrain.
Ce mécanisme déclencheur (trigger) s'exécute systématiquement avant chaque tentative d'insertion d'une nouvelle épissure, garantissant ainsi l'intégrité référentielle de la matrice de brassage en temps réel, sans faille et sans latence.
2.6 Optimisation des Index Spatiaux pour la Production
Dans l'environnement de production de SONATRACH, les requêtes les plus fréquentes consisteront à trouver quelle chambre ou quel câble se trouve dans un rayon donné lors d'un incident. L'utilisation d'index GiST combinée avec l'opérateur spatial && (Bounding Box Intersect) garantit que PostgreSQL n'analyse pas toute la table séquentiellement, mais uniquement le secteur géographique concerné, divisant le temps de calcul par 100.









CHAPITRE 3 : ARCHITECTURE LOGIQUE ET MOTEUR DE ROUTAGE OPTIQUE (pgRouting)
3.1 Abstraction des Circuits Logiques (Couche Services et Liaisons Inter-Sites)
Au-delà de la topologie physique (câbles, tubes et organes de raccordement optique), le système implémente une couche d'abstraction logique permettant à SONATRACH de cartographier et de documenter ses services de transport de données et ses liaisons télécoms inter-sites (ex: liaisons haut débit entre la Direction Générale d'Alger et les centres régionaux ou de maintenance de la wilaya de Boumerdes).
Un Circuit Logique représente un lien de communication immatériel de bout en bout reliant un site source à un site destination. Ce circuit est entièrement dématérialisé dans la base de données et "consomme" un ou plusieurs brins physiques (fiber_cores) à travers des tables d'association intermédiaires. Cela permet de savoir instantanément quelles applications ou liaisons stratégiques transitent par chaque fibre.
3.1.1 Structure des Circuits Logiques (Couche Services)
Au-dessus de l'infrastructure physique décrite dans le chapitre précédent, la plateforme déploie une couche d'abstraction dédiée à la modélisation des services de télécommunications actifs circulant sur le réseau optique.
Schéma des Circuits Logiques (sig_services)
Ce schéma assure la liaison entre le monde physique (brins, câbles) et le monde fonctionnel (services opérationnels) à travers deux entités complémentaires :
•	Circuits logiques : Représentent les liaisons télécoms inter-sites telles qu'elles sont perçues par les équipes d'exploitation. Chaque circuit est identifié par un code unique normalisé SONATRACH (ex: CIR-WAN-ALGER-BOUMERDES-01). Il enregistre le type de service transporté (IP-WAN, INTRANET, CCTV_RÉGIONAL, TÉLÉPHONIE), la bande passante allouée (10 Gbps, 40 Gbps, etc.), les sites de départ et d'arrivée, son statut opérationnel (ACTIF, INACTIF, REPLIÉ), ainsi que la date de mise en service. Cette entité constitue la vue fonctionnelle du réseau destinée aux équipes de supervision.
•	Table de mapping physique/logique : Établit le lien de bout en bout entre chaque circuit logique et les brins physiques qui le supportent. Pour un circuit donné, le système enregistre la séquence ordonnée des brins traversés (ordre de passage), permettant ainsi de reconstituer intégralement le chemin optique emprunté par le signal depuis son site d'origine jusqu'à sa destination. La contrainte d'unicité garantit qu'un même brin n'apparaît qu'une seule fois dans le parcours d'un circuit spécifique. Un index optimisé accélère les requêtes de recherche par circuit.
Cette architecture en deux couches (physique / logique) permet aux administrateurs réseau de manipuler des services agrégés sans avoir à gérer la complexité granulaire des brins individuels, tout en conservant une traçabilité complète jusqu'à l'infrastructure sous-jacente.

3.2 Implémentation du Graphe de Routage via pgRouting (Mode Déconnecté)
Pour permettre le calcul instantané du chemin emprunté par le signal lumineux entre Alger et Boumerdes, et identifier visuellement les tracés alternatifs en cas de coupure, le système transforme la table des câbles (fiber_cables) en un Graphe Topologique Linéaire.
Chaque tracé de câble (LineString) devient un arc (Edge) reliant deux nœuds (Nodes) représentant des chambres de tirage ou des centres de transmission. L'extension pgRouting est configurée en mode Air-Gapped pour exécuter l'algorithme de Dijkstra directement en SQL spatial, sans aucune dépendance à des API cartographiques externes ou cloud.
3.2.1 Préparation de la Table de Routage Réseau
Pour permettre au système de calculer automatiquement les chemins optiques les plus courts ou les plus performants entre deux points du réseau (ex: d'Alger à Boumerdes), la table des câbles est enrichie d'attributs topologiques spécifiques au moteur de routage pgRouting.
Colonnes topologiques ajoutées : Chaque câble se voit attribuer trois nouvelles propriétés :
•	Un identifiant de nœud source (point de départ du tronçon)
•	Un identifiant de nœud cible (point d'arrivée du tronçon)
•	Un coût de distance représentant la longueur physique réelle du câble exprimée en mètres
Calcul automatique du coût : Un mécanisme déclencheur (trigger) se charge de calculer automatiquement ce coût à chaque insertion ou modification d'un câble. Il suffit au système de lire la géométrie du tracé : la longueur est extraite directement des coordonnées spatiales via une fonction native de PostGIS. Aucune saisie manuelle n'est requise.
Initialisation de la topologie globale : Une fois ces attributs préparés, une fonction d'initialisation est exécutée localement sur la base de données. Celle-ci analyse l'intégralité du réseau de câbles (y compris les axes d'Alger et Boumerdes), détecte automatiquement les points d'intersection entre les différents tronçons, et génère les nœuds topologiques avec une tolérance de raccordement d'un mètre. Cette opération, entièrement automatisée, construit le graphe orienté indispensable aux algorithmes de calcul d'itinéraires (plus court chemin, plus faible atténuation, etc.), sans aucune intervention humaine sur le terrain.
Pour initialiser la topologie et créer les nœuds d'intersection automatiques entre les réseaux d'Alger et de Boumerdes sans intervention humaine, la fonction suivante est exécutée localement :
-- Création topologique du graphe (Tolérance de 1 mètre pour le snapping des lignes)
SELECT pgr_createTopology('sig_assets.fiber_cables', 1.0, 'geom', 'cable_id', 'source', 'target');



3.3 Architecture Documentaire des Circuits de Bout en Bout
Le schéma suivant illustre l'isolation et la liaison stricte entre la demande de service logique (ex: Liaison Intranet d'entreprise entre Alger et Boumerdes) et la réalité des infrastructures physiques enterrées.
Diagram 5 – Logical Circuit Architecture
 Diagram 5 – Logical Circuit Architecture
3.4 Simulation de Panne et Calcul de Chemin de Secours (Failover Topologique)
Lorsqu'un incident (Rupture physique) est détecté ou signalé sur un axe principal (ex: rupture de câble suite à des travaux de terrassement à Reghaïa), le module SIG de production utilise l'algorithme de routage pour exclure le câble endommagé et proposer instantanément le chemin alternatif optimal disponible sur le réseau interconnecté.
Diagram 6 – Virtual Optical Path Architecture
 
Diagram 6 – Virtual Optical Path Architecture
3.4.1 Calcul de Routage Alternatif
Lorsqu'un câble est déclaré en panne (ex: sur l'axe Alger-Boumerdes), le système exécute automatiquement un moteur de calcul d'itinéraire alternatif. Ce moteur s'appuie sur l'algorithme de plus court chemin de pgRouting et intègre dynamiquement un filtre excluant les câbles dont le statut opérationnel n'est pas « EN_SERVICE ».
Résultat : La salle de contrôle d'Alger obtient en temps réel un chemin de repli utilisant uniquement les infrastructures encore opérationnelles, sans aucune intervention manuelle. Le calcul est instantané et s'exécute de manière 100% autonome au sein du conteneur PostgreSQL, conformément à l'exigence d'indépendance de l'environnement Air-Gapped.
Valeur ajoutée : Cet outil d'aide à la décision critique permet aux opérateurs du NOC de basculer immédiatement les services impactés vers l'itinéraire alternatif, réduisant ainsi significativement le temps de rétablissement (MTTR) en cas de rupture physique sur l'axe principal.

















CHAPITRE 4 : INFRASTRUCTURE MOBILE (PWA) ET CADRE DE SYNCHRONISATION SÉCURISÉ AIR-GAPPED
4.1 Architecture Progressive Web Application (PWA) Déconnectée
Pour l'exécution des levées topographiques et l'inspection des chambres de tirage sur l'axe Alger-Boumerdes, les 10 tablettes durcies (Lot 4) utilisent une architecture PWA (Progressive Web Application). Contrairement aux applications natives, la PWA s'exécute directement dans le navigateur durci de la tablette sans dépendance vis-à-vis d'un Store externe, ce qui est une exigence fondamentale dans un environnement Air-Gapped
4.1.1 Composants techniques de la PWA
 fig : Composants techniques de la PWA
4.1.2 Structure de stockage IndexedDB
Pour garantir la continuité de service lors des interventions terrain dans des zones sans couverture réseau, l'application mobile PWA utilise un moteur de base de données local intégré au navigateur (IndexedDB). Ce stockage embarqué permet aux techniciens de continuer à travailler même en mode complètement déconnecté.
Stores locaux principaux :
•	Relevés terrain : Chaque intervention est enregistrée localement avec son identifiant unique, sa date et heure, le type d'opération réalisée (inspection, maintenance corrective, relevé OTDR), l'identifiant de l'actif concerné (câble, chambre, équipement), le statut de l'intervention (brouillon, en cours, finalisé), ainsi que sa localisation géographique précise. Une signature numérique et des photographies peuvent être attachées au relevé.
•	Photographies et preuves : Chaque cliché pris sur le terrain est stocké localement avec son identifiant, le lien vers le relevé parent, ses coordonnées GPS, l'horodatage exact, et une empreinte numérique (hash) garantissant l'intégrité et l'authenticité de la preuve visuelle.
Mécanisme de synchronisation : Chaque enregistrement local porte un indicateur d'état de synchronisation (« PENDING », « SYNCED », « CONFLICT »). Dès que le technicien retrouve une connectivité réseau (retour au NOC ou zone couverte), l'application transmet automatiquement les données au serveur central. En cas de conflit (ex: un actif modifié simultanément sur le terrain et au centre de supervision), le système déclenche une procédure de résolution assistée qui préserve l'intégrité des données et évite tout écrasement intempestif.
4.2 Cadre de Synchronisation Sécurisé et Injection des Données (Secure Ingestion Framework)
Puisque le serveur central de production (Alger) est strictement isolé (Air-Gapped), le transfert des données relevées par les tablettes vers la base de données principale PostgreSQL s'effectue via un protocole physique hautement sécurisé (Sneakernet contrôlé) lors du retour des équipes aux centres de maintenance d'Alger ou de Boumerdes.
4.2.1 Protocole de Transfert et Station de Quarantaine
Le fichier d'export généré par la PWA (un package chiffré contenant le JSON des données métiers et les photos compressées) ne peut pas être injecté directement dans le serveur de production. Il suit le pipeline de sécurité suivant 
 
fig / Pipeline de synchronisation Air-Gapped
4.3 Moteur Anti-Collision et Gestion Avancée des Conflits
Le plus grand défi d'un SIG de fibre optique en mode déconnecté est le scénario où deux tablettes (ou une tablette et le serveur central) modifient le même actif physique (ex: la Chambre de tirage CH-BOUMERDES-02) au même moment en mode hors-ligne.
Pour protéger l'intégrité des données de SONATRACH, le système interdit formellement la règle simpliste du "Dernier Écrasement Gagne" (Last Write Wins), qui risquerait de détruire des rapports de maintenance critiques. Il implémente un Moteur Anti-Collision basé sur une file d'attente d'arbitrage.
4.3.1 Gestion Avancée des Conflits de Synchronisation
Dans un environnement où plusieurs tablettes terrain peuvent intervenir sur les mêmes actifs réseau (câbles, chambres, équipements) et où le réseau peut être intermittant, la plateforme intègre un mécanisme robuste de détection et de résolution des conflits de données.
Principe de fonctionnement :
Lorsqu'une tablette terrain se synchronise avec le serveur central, le système compare automatiquement la version des données locales avec celle hébergée sur la base de données centrale. Si une divergence est détectée (ex: le même câble a été modifié à la fois par un technicien sur le terrain et par un superviseur au NOC), un enregistrement de conflit est créé dans une table dédiée sans altérer les données existantes.
Types de conflits détectés :
•	Conflit d'attributs : Une propriété textuelle ou numérique d'un actif a été modifiée différemment sur la tablette et sur le serveur (ex: statut opérationnel, date d'inspection, observations techniques).
•	Conflit géométrique : La localisation spatiale d'un actif (position GPS d'une chambre, tracé d'un câble) a été modifiée simultanément sur les deux supports.
•	Conflit de version : La tablette a tenté de modifier un actif qui a déjà été supprimé ou profondément restructuré sur le serveur central depuis le dernier relevé terrain.
Processus de résolution :
Chaque conflit est horodaté et enregistre l'identifiant de la tablette concernée ainsi que les deux versions en présence (version serveur actuelle et version tablette entrante). Un administrateur ou superviseur peut ensuite consulter l'interface dédiée pour visualiser les différences et choisir la méthode de résolution appropriée :
•	Préserver la version serveur (les modifications terrain sont ignorées)
•	Appliquer la version tablette (les modifications terrain remplacent les données centrales)
•	Fusion manuelle (un opérateur compose une nouvelle version à partir des deux sources)
Une fois résolu, le conflit est archivé avec la méthode utilisée et l'identifiant de l'opérateur ayant effectué la résolution, garantissant ainsi une traçabilité complète des arbitrages. Des index optimisés permettent d'interroger rapidement les conflits non résolus par actif ou par tablette.
Valeur ajoutée pour la maintenance terrain :
Ce mécanisme élimine les risques de perte de données lors des interventions simultanées sur le réseau, particulièrement critiques lors des opérations de grande envergure (travaux de réhabilitation sur l'axe Alger-Boumerdes, interventions d'urgence après rupture). Les techniciens terrain peuvent continuer à travailler sans connexion, l'intégrité des données étant garantie automatiquement lors de la resynchronisation ultérieure.

4.3.2 Logique d'Arbitrage Automatisé des Conflits
Pour automatiser la détection et le traitement initial des conflits sans intervention humaine systématique, la plateforme intègre un moteur d'arbitrage déclenché automatiquement lors de chaque tentative de synchronisation depuis une tablette terrain.
Principe de l'arbitrage automatique :
Lorsqu'un package de données arrive du terrain (via la file d'attente de synchronisation), le système exécute une séquence de vérification en plusieurs étapes avant toute insertion dans la base centrale :
1.	Calcul d'empreinte numérique : Le système calcule un identifiant unique (hash) représentant l'état exact de l'actif concerné tel qu'il est actuellement stocké sur le serveur central. Ce hash reflète à la fois les attributs métier et la géométrie spatiale.
2.	Comparaison avec la version terrain : Ce hash est comparé à celui qui a été envoyé par la tablette (calculé au moment du relevé terrain). Si les deux empreintes sont identiques, aucune modification n'a eu lieu sur le serveur depuis le départ du technicien : la mise à jour est appliquée normalement.
3.	Détection de conflit : Si les empreintes diffèrent, cela signifie que le même actif a été modifié à la fois sur le serveur (par un autre opérateur au NOC) et sur la tablette terrain. Le système déclenche alors automatiquement une procédure de confinement :
•	Enregistrement du conflit : Les deux versions (celle du serveur et celle de la tablette) sont sauvegardées dans la table des conflits avec l'identifiant de la tablette, l'horodatage du relevé terrain, et le type de conflit identifié.
•	Mise en quarantaine de l'actif : L'actif concerné (ex: une chambre de tirage, un tronçon de câble) voit son statut opérationnel basculer automatiquement en « Maintenance ». Cela génère une alerte visuelle immédiate sur le mur d'images du NOC d'Alger, signalant aux superviseurs qu'une réconciliation manuelle est requise.
•	Journalisation dans l'audit trail : Toute la séquence (détection, quarantaine, enregistrement du conflit) est inscrite dans l'historique d'audit de la plateforme, garantissant une traçabilité intégrale de l'événement.
4. Blocage de l'ingestion automatique : La mise à jour terrain n'est pas appliquée tant que le conflit n'a pas été résolu manuellement par un superviseur. Le package entrant est placé en attente, évitant ainsi tout écrasement intempestif de données.
Valeur ajoutée pour le NOC d'Alger :
Cette logique d'arbitrage automatique permet aux superviseurs de se concentrer uniquement sur les cas problématiques (conflits avérés) sans avoir à valider manuellement chaque relevé terrain conforme. L'alerte visuelle sur le mur d'images 4×4 garantit une réactivité maximale lorsqu'un conflit est détecté, permettant une résolution rapide et une reprise immédiate des opérations de maintenance sur le terrain.
4.4 Traçabilité et Audit de Sécurité des Flux Physiques
Pour garantir une étanchéité absolue de l'infrastructure informatique d'Alger, chaque événement d'ingestion met à jour un registre d'audit non modifiable, permettant de tracer quelle tablette (via son numéro de série unique) a injecté des modifications sur le réseau des wilayas d'Alger et de Boumerdes.
4.4.1 Journal de Traçabilité des Synchronisations
Pour garantir une traçabilité exhaustive de tous les flux de données entrants dans l'environnement Air-Gapped, la plateforme enregistre systématiquement chaque opération de synchronisation provenant des tablettes terrain dans un journal d'audit dédié.
Informations enregistrées pour chaque synchronisation :
•	Identifiant de la tablette : Chaque appareil mobile autorisé est enregistré avec son identifiant unique, permettant de retracer l'origine de chaque flux de données.
•	Opérateur responsable : L'utilisateur (technicien terrain) ayant réalisé le relevé est associé à la transaction, assurant une imputabilité claire des modifications apportées au réseau.
•	Empreinte du package : Un hash SHA256 est calculé pour l'intégralité du package de données entrant, garantissant son intégrité et permettant de vérifier qu'aucune altération n'a eu lieu pendant le transfert physique (via la station de quarantaine).
•	Contrôle de sécurité : Le résultat du scan antivirus effectué lors du passage par la station de quarantaine est enregistré (propre, infecté, en attente), ainsi que l'identifiant de la station ayant réalisé le contrôle.
•	Statut d'ingestion : L'issue finale de la tentative de synchronisation est documentée (acceptée, rejetée, conflit détecté, en attente). En cas de conflit, le nombre de conflits détectés est comptabilisé.
•	Horodatage et opérateur : La date et l'heure exactes du traitement sont enregistrées, ainsi que l'identifiant de l'opérateur NOC ayant validé ou rejeté l'ingestion (le cas échéant).
•	Vérifications cryptographiques : L'état de la vérification de signature numérique (authenticité de l'opérateur) et de l'intégrité SHA256 sont conservés comme preuves non répudiables.
Valeur ajoutée pour la conformité SONATRACH :
Ce journal constitue une preuve d'audit inaltérable permettant à la Direction Télécommunications (TRC) de :
•	Retracer l'origine de toute modification du réseau (quelle tablette, quel technicien, à quelle heure)
•	Démontrer la conformité des procédures de quarantaine et de contrôle antivirus (exigence Air-Gapped)
•	Justifier les arbitrages en cas de litige sur une modification contestée
•	Analyser les causes d'échecs de synchronisation récurrents (par tablette, par zone géographique, par type d'actif)
Des index optimisés permettent d'interroger rapidement ce journal par tablette, par statut d'ingestion, ou par période, facilitant les missions d'audit interne ou externe.
4.4.2 Schéma récapitulatif de la traçabilité

 
Fig  / 4.4.2 Schéma récapitulatif de la traçabilité
4.5 Récapitulatif des Tables et Schémas Utilisés
Schéma	Table	Rôle dans la synchronisation
sig_mobile	field_surveys	Stockage des relevés terrain
sig_mobile	survey_photos	Photos géolocalisées et signatures
sig_mobile	gps_tracks	Traces GPS des déplacements
sig_mobile	mobile_device_registry	Registre des 10 tablettes autorisées
sig_mobile	mobile_sync_logs	Logs des synchronisations
sig_mobile	sync_conflicts	EXTENSION : Gestion des conflits
sig_mobile	sync_audit_journal	EXTENSION : Traçabilité des flux
sig_assets	assets	Actifs (avec statut operational_status)
sig_network	chambers	Chambres de tirage / raccordement
sig_audit	change_history	Journal d'audit immuable
sig_security	system_users	Utilisateurs et signatures numériques

4.6 Résumé des Garanties Apportées à SONATRACH

Garantie	Description
Sécurité Air-Gapped	Aucune connexion réseau directe entre les tablettes et le serveur central
Protection antivirus	Station de quarantaine avec scan obligatoire (ClamAV / Kaspersky)
Intégrité des données	Empreinte SHA256 + signature numérique de l'opérateur
Gestion des conflits	Pas d'écrasement de données, passage obligatoire par revue manuelle
Traçabilité complète	Journal des synchronisations + audit trail immuable
Conformité	Respect des règles d'éthique SONATRACH et des lois algériennes
Ce framework de synchronisation sur mesure garantit à SONATRACH une résilience absolue : aucune perte de données d'inspection, une immunité totale contre les attaques de type injection par clés USB, et un contrôle souverain et centralisé de la cartographie du réseau depuis la salle de contrôle d'Alger.
Note : Les tables sync_conflicts et sync_audit_journal sont des extensions proposées pour la gestion avancée des conflits. Elles sont conçues pour s'intégrer parfaitement avec le schéma existant sig_mobile sans rupture de compatibilité.



CHAPITRE 5 : ANALYSE OTDR, GESTION DES INCIDENTS ET CENTRE DE SUPERVISION (VIDEO WALL)
5.1 Paradigme D'ingestion Duale Des Données Et Archivage Référentiel (.Sor)
Afin de concilier la fluidité extrême de l'affichage cartographique sur le Mur d'images 4x4 et le respect scrupuleux des obligations juridiques et de recette technique de SONATRACH, la plateforme abandonne le décodage lourd ou le parsing automatique des fichiers binaires au sein du moteur SIG. Elle déploie à la place un modèle d'Ingestion Duale qui sépare structurellement les flux de données opérationnels des documents légaux d'archivage.
5.1.1 Traitement des Données Géospatiales et Métiers (Moteur PostGIS)
Toutes les opérations d'analyse spatiale, de calcul de pannes, de génération de Heatmaps de récurrence et de routage (via pgRouting) s'appuient exclusivement sur des données structurées et typées, indexées en base de données :
-	Sur le terrain, l'opérateur reporte manuellement ou via l'interface optimisée de la PWA mobile les valeurs clés lues directement sur l'écran de son appareil réflectomètre OTDR (Atténuation globale en dB, coefficient linéique en dB/Km, localisation métrique exacte de l'événement et pertes aux points de soudure).
-	Ces valeurs numériques et textuelles sont immédiatement encapsulées et insérées comme attributs alphanumériques au sein des tables PostgreSQL natives (`sig_assets.fiber_cables`, `sig_topology.fiber_splices`).
-	Avantage Stratégique : Les requêtes spatiales s'exécutent en quelques millisecondes. Cela garantit un rendu fluide à 60 FPS sur le mur d'images du NOC d'Alger, sans aucune latence système et avec une indépendance totale vis-à-vis des logiciels ou formats propriétaires des fabricants d'OTDR (EXFO, VIAVI, JDSU).
5.1.2 Mécanisme d'Amarrage Documentaire et Référentiel des Mesures OTDR
Le fichier binaire .SOR (Standard Bellcore/Telcordia GR-196) demeure la preuve juridique inaltérable de la qualité de la liaison optique en cas de litige ou de recette technique. La plateforme adopte une approche non intrusive : elle ne décode pas le contenu binaire du fichier dans la base de données, mais maintient un pointeur logique strict associant chaque fichier aux actifs concernés.
Structure du référentiel documentaire :
Une table dédiée enregistre pour chaque fichier de mesure OTDR les informations suivantes :
•	Lien vers l'infrastructure : Identifiant unique du câble de fibre optique concerné par la mesure, permettant de remonter l'historique complet des tests effectués sur une liaison donnée.
•	Identifiant métier de la mesure : Code normalisé SONATRACH (ex: MES-FO-ALGER-BOUMERDES-2026-06) facilitant la recherche et le classement documentaire.
•	Emplacement physique du fichier : Chemin d'accès absolu vers le fichier .SOR stocké sur le volume de stockage dédié (partition isolée haute capacité). Le fichier brut n'est pas stocké dans la base de données, ce qui préserve les performances.
•	Empreinte d'intégrité : Hash SHA256 calculé lors de l'importation, garantissant que le fichier n'a pas été altéré depuis son extraction depuis l'appareil OTDR.
•	Métadonnées techniques : Date de réalisation de la mesure, nom de l'opérateur ayant effectué le test, et valeur d'atténuation globale en dB (saisie manuellement ou extraite des métadonnées de base du fichier).
•	Traçabilité d'importation : Date et heure d'injection dans le système, avec possibilité d'ajouter des commentaires techniques pour contextualiser la mesure.
Optimisation des requêtes : Un index dédié sur l'identifiant du câble accélère les recherches documentaires par infrastructure, permettant aux ingénieurs du NOC d'Alger d'accéder instantanément à l'historique complet des mesures d'un tronçon donné.
5.1.3 Workflow Technique d'Archivage et Accessibilité des Traces
L'acheminement et l'exploitation des fichiers physiques `.SOR` suivent un protocole strict garantissant l'étanchéité de l'environnement Air-Gapped :
1. Injection et Quarantaine : Le fichier `.SOR` extrait de l'appareil terrain est transféré via la station de quarantaine sécurisée. Lors du téléversement final sur la plateforme au niveau du NOC, le système calcule instantanément son empreinte numérique unique (Hash SHA256) pour garantir sa non-répudiation et son inaltérabilité dans le temps.
2. Déplacement vers le volume de stockage interne : Le fichier physique est automatiquement renommé selon la nomenclature officielle de SONATRACH TRC (incluant le code de la liaison et la date), puis migré vers le volume de stockage dédié sur le serveur de production (partition isolée haute capacité) avec stockage redondant RAID 5 intégré au serveur de production. Son chemin d'accès absolu est alors injecté dans le champ chemin_stockage_interne.
3. Consultation Experte à la Demande : Depuis la console cartographique d'Alger ou d'Arzew, les ingénieurs réseau n'interrogent pas une base de données alourdie. D'un simple clic sur l'infrastructure concernée, l'interface propose un hyperlien permettant de télécharger instantanément la trace `.SOR` originale. L'ingénieur peut alors l'ouvrir directement sur son logiciel expert de bureau (ex: Fiberizer, FastReporter) pour analyser la forme physique de l'onde lumineuse lors des phases d'audit ou d'expertise technique approfondie.



Diagram 7 – OTDR Technical Workflow
 
Diagram 7 – OTDR Technical Workflow

5.2 Gestion des Incidents Réseau et Analyse Spatiale de l'Impact
Lorsqu'un câble de fibre optique subit une dégradation ou une rupture physique (ex: sectionnement accidentel lors de travaux de terrassement au niveau de la commune de Reghaïa), le système offre un outil d'analyse spatiale immédiat pour évaluer l'impact sur les liaisons de communication inter-sites de SONATRACH.
5.2.1 Structure de Suivi des Incidents et des Ordres de Travail
Pour assurer une gestion rigoureuse des pannes et interventions sur le réseau de fibre optique, la plateforme déploie deux entités complémentaires traçant l'intégralité du cycle de vie d'un incident, depuis sa détection jusqu'à sa résolution.
Enregistrement des incidents réseau :
Chaque événement perturbateur affectant l'infrastructure optique est consigné dans un référentiel d'incidents qui capture :
•	Identifiant unique de l'incident : Code normalisé SONATRACH (ex: INC-2026-REGHAIA-001) facilitant le référencement et la communication entre les équipes.
•	Lien vers l'infrastructure impactée : Référence vers le câble de fibre optique concerné par la panne, permettant de déclencher automatiquement les analyses d'impact (calcul des services coupés, zones géographiques affectées).
•	Description et gravité : Texte libre détaillant la nature de la panne (rupture, affaiblissement, vandalisme), associé à un niveau de criticité (CRITIQUE, MAJEURE, MINEURE) guidant la priorisation des interventions.
•	Suivi temporel : Horodatage de la détection et, le cas échéant, de la résolution complète de l'incident. Ces dates alimentent automatiquement les indicateurs de performance (MTTR) et les tableaux de bord du NOC.
•	Statut opérationnel : État d'avancement de la prise en charge (OUVERT, EN_COURS, RESOLU), visible en temps réel sur le mur d'images 4×4 avec code couleur associé.
Gestion des ordres de travail (work orders) :
Pour chaque incident déclaré, le système permet de créer un ou plusieurs ordres de travail destinés aux équipes de maintenance terrain. Chaque ordre de travail enregistre :
•	Lien vers l'incident parent : Association directe permettant de remonter de l'ordre de travail à l'incident d'origine et vice-versa.
•	Code unique de l'ordre : Identifiant métier normalisé pour le suivi logistique et la facturation éventuelle.
•	Équipe assignée : Référence vers l'équipe de maintenance (Alger, Boumerdes, etc.) responsable de l'intervention, assurant une traçabilité claire des responsabilités.
•	Description des travaux : Détail des actions à réaliser sur le terrain (localisation de la chambre de tirage, opérations de soudure, tests OTDR post-intervention).
•	Suivi d'exécution : Statut de l'ordre (ASSIGNE, EN_COURS, CLOTURE) permettant aux superviseurs du NOC de visualiser l'avancement des interventions en temps réel.
•	Valeur ajoutée pour la supervision :
•	Cette double structure (incident + ordres de travail) permet au centre de supervision d'Alger de :
•	Déclencher automatiquement la création d'un ordre de travail dès qu'un incident critique est détecté
•	Visualiser sur la carte la localisation de tous les incidents en cours et les équipes assignées
•	Calculer automatiquement les indicateurs de performance (temps moyen de résolution par type d'incident, par équipe, par zone géographique)
•	Générer des rapports d'audit pour la Direction Télécommunications d'Arzew




5.2.2 Processus Technique d'Analyse d'Impact Géographique
Dès l'ouverture d'un incident, l'administrateur système peut exécuter une fonction de traçabilité spatiale. Grâce aux jointures d'intégrité référentielle programmées dans la base de données, le moteur effectue instantanément le parcours suivant :

Diagram 8 – Network Impact Analysis
 
Diagram 8 – Network Impact Analysis

5.3 Architecture Technique du Centre de Supervision (Video Wall 4×4)
Conformément au cahier des charges de SONATRACH, le centre de supervision d'Alger est équipé d'un  Mur d'images 4×4. L'intégration du SIG sur cette infrastructure d'affichage n'utilise aucun plugin propriétaire, mais s'appuie entièrement sur les capacités natives du moteur cartographique de production.
5.3.1 Optimisation du Rendu Graphique (MapLibre GL JS & Tuiles Vectorielles)
Pour assurer un affichage fluide et ultra-rapide des milliers d'actifs géographiques (câbles, chambres, manchons) sur une surface d'affichage en très haute résolution (Multi-écrans 4K assemblés), l'application utilise la technologie des Tuiles Vectorielles (Vector Tiles - Protocole MVT) générées localement par le conteneur GeoServer.
•	Accélération Matérielle : La bibliothèque cartographique MapLibre GL JS utilise le protocole WebGL de la station de travail dédiée au mur d'images. Le rendu des lignes de fibres et des polygones des infrastructures est calculé directement par la carte graphique (GPU) locale, évitant les saccades et maintenant un rafraîchissement constant à 60 FPS, même lors des zooms intensifs sur les réseaux complexes d'Alger et de Rouiba.
•	Mode Écran de Veille & Supervision Fixe : L'application intègre un mode de rafraîchissement asynchrone (Long-Polling local interne ou Server-Sent Events simulés dans la VM). Dès qu'un administrateur valide l'ingestion d'un package de terrain ou déclare un incident à Reghaïa, la base de données PostgreSQL notifie l'API GeoDjango. La carte affichée sur le Video Wall met à jour la couleur de l'actif concerné en temps réel (ex: passage du vert au rouge clignotant pour un câble en panne) sans nécessiter de rechargement complet de la page web.




















CHAPITRE 6 : SECURITE CYBERNETIQUE, SUPERVISION ET RECOVERY (BACKUP & PRA)
6.1 Architecture de Sécurité et Contrôle d'Accès Stricte (RBAC & RLS)
L'infrastructure étant totalement isolée (Air-Gapped), la sécurité périphérique repose sur l'étanchéité des accès réseaux et applicatifs. Le système applique le principe du moindre privilège à tous les niveaux.
6.1.1 Authentification et Gestion des Rôles (RBAC Applicatif)
L'accès à l'application web SIG (depuis le NOC d'Alger ou les postes de Boumerdes) est protégé par un mécanisme d'authentification robuste basé sur des Tokens JWT (JSON Web Tokens) à durée de vie limitée (1 heure), signés cryptographiquement en local par le conteneur GeoDjango.
Le référentiel des droits d'accès repose sur une matrice de contrôle organisée autour de cinq profils fonctionnels hiérarchiques :
Profil	Niveau	Droits principaux
Administrateur	0	Gestion totale du système, création/révocation des comptes, audit complet
Superviseur Central	1	Supervision en temps réel, gestion des incidents, validation des interventions
Responsable de Région	2	Gestion des actifs sur sa wilaya, coordination des équipes terrain
Technicien Terrain	3	Consultation et mise à jour des constats OTDR, déclaration des pannes
Invité Consultant	4	Visualisation cartographique uniquement, export de rapports
Chaque profil se voit attribuer un niveau de privilège numérique permettant une comparaison rapide des droits d'élévation. La plateforme implémente systématiquement la validation des droits avant toute opération d'écriture, de modification ou de suppression des infrastructures critiques (câbles, chambres, manchons).
6.1.2 Sécurité au Niveau de la Ligne Spatiale (RLS) - Périmètre Simplifié

Dans le contexte du projet (2 wilayas : Alger et Boumerdes), 
**le filtrage géographique par wilaya (RLS) n'est pas activé** 
car tous les actifs sont gérés depuis le NOC Alger.

📌 **Note d'évolutivité :** 
L'architecture RLS est prévue pour supporter une extension 
à l'ensemble des wilayas si Sonatrach souhaite étendre 
la solution à tout le territoire national.
→ Activation par paramètre de configuration
→ Aucun développement supplémentaire nécessaire
6.1.3 Politique de Mots de Passe et Authentification Forte (MFA)

• Chiffrement des mots de passe : Stockage en base de données via 
  bcrypt (coût de hachage = 12) ou Argon2id.
• Politique de complexité : 
  - Longueur minimale : 12 caractères
  - Majuscules, minuscules, chiffres, caractères spéciaux.
  - Interdiction des mots de passe communs.
• Expiration : 90 jours (renouvellement obligatoire).
• MFA (Multi-Factor Authentication) : 
  - Optionnel dans l'offre de base.
  - Disponible en option via TOTP (Google Authenticator / FreeOTP).
  - Recommandé pour les profils Administrateur et Superviseur Central.

6.1.4 Traçabilité et Journalisation (Audit Log)

Toutes les actions critiques sont enregistrées dans une table d'audit dédiée :

 
Fig 01 : Actions enregistrées par l'audit trail — sig_audit.change_history
• Rétention : 1 an minimum (conformité RGPD / exigences Sonatrach)
• Consultable uniquement par les profils Administrateur
• Export possible en CSV/PDF pour audit externe

✅ Table dédiée : log_audit (dans schéma sig_security)





6.1.5 Matrice des Permissions (RBAC Étendu)

La matrice RBAC est définie selon 6 groupes de permissions :
 
✅ Configuration stockée dans la table rbac_permissions
✅ Vérification à chaque requête API (middleware Django).
✅ JWT Token contenant le `role_id` de l'utilisateur.

6.1.6 Procédure de Contournement d'Urgence ("Break Glass")

• Compte super-admin dédié (accès 30 min)
• Mot de passe stocké en coffre-fort
• Changé après chaque utilisation
• Journalisation obligatoire

6.2 Intégration du Pare-feu Physique UTM .
Le filtrage réseau périmétrique est assuré par l'Appliance Pare-feu Physique  installée en tête de rack 1U. Puisque l'environnement est déconnecté d'Internet, le pack de licences de sécurité est configuré pour fonctionner en mode de base de données locale (Offline Signatures Update).
•	Cloisonnement par VLANs : Le Pare-feu segmente le trafic local en trois réseaux locaux virtuels isolés :
1.	VLAN 10 - SIG_PROD : Dédié exclusivement au trafic entre le serveur central et le commutateur réseau manageable 
2.	VLAN 20 - VIDEOWALL : Flux d'affichage vers le contrôleur du mur d'images 4×4.
3.	VLAN 30 - INSPECTION : Dédié au raccordement temporaire des tablettes PWA sur la station de quarantaine.
•	Filtrage des Flux Internes (Matrice de Flux) : Le Pare-feu bloque tout protocole non explicite. Seuls les ports 443 (HTTPS) vers le conteneur Nginx et 5432 (PostgreSQL) entre les deux VMs internes (via translation de ports contrôlée) sont autorisés.

6.2.1 Validation et Tests de Sécurité
 
6.2.2 Plan de Réponse aux Incidents de Sécurité (IRP)
 
6.3 Topologie Technique de l'Accès et de l'Affichage Longue Distance (Axe Alger NOC - Arzew)
Considérant le positionnement stratégique du projet, la plateforme SIG doit assurer une continuité numérique et visuelle parfaite entre le Centre National de Supervision Réseau (NOC d'Alger), hub opérationnel hébergeant l'infrastructure centrale et le mur d'images de commandement, et la Direction des Télécommunications à Arzew (TRC/DTLC), pôle de pilotage stratégique doté exclusivement de trois (03) stations de travail à haute performance connectées à distance.
Pour garantir un accès fluide et une haute disponibilité des données cartographiques sur une distance de ~400 km tout en respectant scrupuleusement le cloisonnement Air-Gapped, l'architecture d'interconnexion s'appuie sur une topologie centralisée déclinée en deux modes opérationnels (Nominal Connecté / Secours Local Déconnecté) :
6.3.1 Mode Nominal : Flux de Streaming Vectoriel et Tunneling Sécurisé WAN
Le soumissionnaire s'appuie sur l'infrastructure de transport privée existante de SONATRACH (Backbone SDH/MPLS de l'Intranet d'entreprise) pour acheminer les flux applicatifs sans aucun déploiement de serveur ni d'équipement d'affichage lourd à Arzew :
1.	Architecture Centralisée et Requêtage Distant : L'unique base de données PostgreSQL/PostGIS réside au NOC d'Alger. Les trois (03) postes clients d'Arzew exécutent une interface Web (PWA / Frontend optimisé WebGL2). Les requêtes géographiques et les flux de rafraîchissement cartographique sont traités par le serveur central d'Alger et poussés instantanément vers les écrans des postes d'Arzew, assurant la consultation en temps réel des tableaux de bord de la Direction Générale.
2.	Tunneling Matériel Étanche et WebSockets : Les flux d'affichage web et d'événements (Port 443 / HTTPS et WSS pour les alarmes temps réel) sont entièrement encapsulés de bout en bout. Ils transitent depuis le Pare-feu UTM d'Alger (Lot 7a) à travers le backbone TRC pour interroger directement le Reverse Proxy (Nginx) central, garantissant une isolation totale vis-à-vis d'Internet et excluant toute ouverture du port natif de la base de données (5432) sur le réseau étendu (WAN).
6.3.2 Mode Fallback : Mode Déconnecté par Cache Progressif Local (PWA)
En cas de coupure ou d'instabilité de la liaison WAN/MPLS entre Alger et Arzew, l'étanchéité et la continuité de service sont maintenues de manière autonome au niveau des postes clients, sans nécessiter d'infrastructure locale :
1.	Persistance par Cache Local (IndexedDB) : Grâce à l'architecture PWA (Progressive Web App) implémentée sur les 3 postes clients d'Arzew, les tuiles cartographiques vectorielles (Vector Tiles) et les données du réseau de fibre optique précédemment consultées restent stockées localement en mode lecture seule dans le cache persistant du navigateur. Cela évite l'interruption de l'affichage sur les postes d'Arzew et maintient la visibilité opérationnelle de la dernière situation connue.
2.	Resynchronisation Automatique : Dès le rétablissement de la liaison réseau privée (Backbone MPLS TRC), les sessions WebSockets se reconnectent automatiquement à l'infrastructure centrale du NOC d'Alger pour mettre à jour les alertes de coupure et rafraîchir l'état dynamique des lignes de fibre optique, sans aucune intervention humaine.
 Diagram 13 bis – Architecture WAN et Flux de Supervision (Alger NOC - Arzew)
6.3.3 Chiffrement des Données au Repos

• PostgreSQL : Extension pgcrypto, colonnes sensibles chiffrées
• Sauvegardes : AES-256 des fichiers pg_dump
• Disques SSD : Auto-chiffrement (SED)
6.4 Architecture de Supervision et Monitoring Applicatif (Grafana Stack)
Pour surveiller les performances de la machine virtuelle unique sans utiliser d'agents cloud, la pile Docker intègre une couche de supervision locale légère composée de Prometheus (collecteur de métriques) et Grafana (visualisation graphique).

 Diagram 14 – Local Monitoring Architecture
6.5 Stratégie de Sauvegarde et Plan de Reprise d'Activité (PRA) sur le volume de stockage dédié
La tolérance aux pannes et la résilience absolue des données de SONATRACH reposent sur le volume de stockage dédié sur le serveur de production (partition isolée haute capacité) avec stockage redondant RAID 5 intégré au serveur de production.
6.5.1 Automatisation de la Sauvegarde (Backup Pipeline)
Chaque nuit à 01h00, la VM N°2 (Serveur de Backup) déclenche un script automatisé non intrusif qui réalise les actions suivantes :
1.	Cliché Instantané (Snapshot) : Capture de l'état de la VM_SIG_PROD au niveau de l'hyperviseur.
2.	Sauvegarde à Froid de la Base de Données : Exécution d'un pg_dump compressé et chiffré du schéma complet (V14).
3.	Séquence de Transfert : Envoi du package résultant via un transfert vers le volume d'archivage interne de la VM de Backup.

6.5.2 Politique de Rétention des Données sur le volume de stockage interne
•	Rétention Quotidienne (Daily) : Conservation des 7 derniers jours (Clichés glissants).
•	Rétention Hebdomadaire (Weekly) : Conservation des 4 dernières semaines.
•	Archives Historiques : Verrouillage d'une copie mensuelle non modifiable (WORM) pour l'historique de maintenance des réseaux d'Alger et de Boumerdes.
6.5.3 Indicateurs de Résilience Critiques (Métriques RPO / RTO)
En cas de sinistre matériel total (ex: destruction physique du serveur de production du Lot 1), le Plan de Reprise d'Activité (PRA) s'appuie sur deux engagements techniques :
 Diagram 15 – Disaster Recovery Architecture & SLA
6.5.3 Vérification d'Intégrité des Sauvegardes

• Hash SHA-256 après chaque pg_dump
• Fichier .sha256 stocké à côté du backup
• Vérification automatique lors des tests
• Alerte Grafana si checksum invalide

6.5.4 Test de Restauration

 

6.6  NOTE TECHNIQUE – Périmètre du Plan de Reprise d'Activité (PRA)

**1. Périmètre inclus dans l'offre**

L'offre intègre un Plan de Reprise d'Activité complet conforme aux 
exigences du dossier de consultation :

 

Ce périmètre couvre les sinistres suivants :

- ✅ Panne matérielle du serveur
- ✅ Corruption logicielle
- ✅ Erreur humaine
- ✅ Cyberattaque (cryptolocker, etc.)

**2. Limites du périmètre actuel**

Le cahier des charges ne prévoit pas de **site de secours géographiquement distant** 
(disaster recovery inter-sites, exemple : Alger ↔ Arzew).

**Conséquence :**
En cas de sinistre majeur affectant l'intégralité du site NOC Alger 
(incendie, inondation, destruction volontaire) :
- → La restauration **ne pourra pas** être effectuée dans le RTO de 4h
- → Le délai de reprise sera fonction de la reconstruction du site

**Rappel :** Cette configuration est **conforme au cahier des charges** 
tel que rédigé. Aucune exigence de site distant n'y figure.

**3. Engagement final**

 
	












CHAPITRE 7 : INVENTAIRE OPTIQUE INTERNE ET FOND CARTOGRAPHIQUE RASTER


7.1 Positionnement Stratégique du Module d'Inventaire

Au-delà de la topologie macro du réseau (câbles, chambres, circuits logiques) traitée dans les chapitres précédents, la maîtrise opérationnelle complète d'une infrastructure fibre optique de la dimension du réseau SONATRACH TRC (350 km, 45 sites, axes Alger-Boumerdes) exige une granularité technique supplémentaire : la gestion précise des équipements passifs de terminaison installés à l'intérieur de chaque site terminal.

Ce chapitre décrit l'architecture du module d'inventaire interne (sig_inventory), qui modélise la hiérarchie physique complète depuis le Répartiteur Optique de Distribution (ODF) jusqu'au port de brassage individuel, ainsi que le sous-système de fond cartographique raster haute résolution opérant en environnement Air-Gapped.


7.2 Architecture de l'Inventaire des Équipements Passifs (sig_inventory)

7.2.1 Positionnement dans la Chaîne Physique Complète

La chaîne physique d'un signal optique dans le réseau SONATRACH suit la hiérarchie suivante, de l'extérieur vers l'intérieur du site terminal :

 
Fig 7.1 / Chaîne physique complète de terminaison optique au sein d'un site SONATRACH
7.2.2 Structure de l'Inventaire des Équipements Passifs et Actifs
Le module d'inventaire interne est structuré en cinq entités interdépendantes couvrant l'intégralité des équipements passifs et actifs présents dans les 45 sites du réseau.
Équipements actifs réseau :
Cette table enregistre l'ensemble des équipements électroniques actifs installés dans les sites SONATRACH (commutateurs, routeurs, serveurs, pare-feux). Pour chaque équipement, le système conserve son numéro de série unique, son nom d'hôte, son fabricant et son modèle. L'adresse IP, la date d'installation et le statut opérationnel (ACTIF, HORS SERVICE, MAINTENANCE) complètent le référentiel. Chaque équipement est rattaché à un actif parent dans le schéma sig_assets, permettant une localisation géographique précise.
Répartiteurs Optiques de Distribution (ODF) :
Les ODF constituent le point d'entrée des câbles de fibre optique dans les sites terminaux. Chaque ODF est identifié par un code unique, rattaché à l'actif (bâtiment ou site) qui l'héberge, et enregistre le nombre total de ports ainsi que le type de connecteur standardisé (SC/APC, LC/APC, etc.). Cette table sert de point d'ancrage pour toute la chaîne de terminaison optique interne.
Ports ODF individuels :
Chaque port d'un ODF est modélisé individuellement pour permettre une traçabilité fine. Chaque port enregistre son numéro et son étiquette, le type de connecteur, et surtout le lien direct vers le brin physique (core_id) qui arrive depuis le réseau extérieur. Le statut administratif (ACTIF, DÉSACTIVÉ, RÉSERVÉ) permet de gérer les évolutions du réseau. Une contrainte garantit l'unicité du couple ODF/numéro de port, évitant toute duplication.
Panels de brassage (Patch Panels) :
Situés en aval des ODF, les panels de brassage assurent la distribution des signaux optiques vers les équipements actifs. Chaque panel est identifié par un code unique, rattaché à un site, et enregistre son nombre total de ports (généralement 24 ou 48) ainsi que le type de connecteur. Le statut du panel (ACTIF, HORS SERVICE) permet de suivre les phases de maintenance ou de réaménagement des salles techniques.
Cross-connexions (brassage passif par jarretières) :
Cette table constitue le cœur de la traçabilité de bout en bout. Elle enregistre chaque liaison physique réalisée à l'aide d'une jarretière optique entre :
•	Un port ODF et un port de panel de brassage
•	Un port ODF et un port d'équipement actif
•	Un port de panel et un port d'équipement actif
Pour chaque cross-connexion, le système conserve le type d'extrémité source (A), le type d'extrémité destination (Z), les identifiants des ports concernés, la référence de la jarretière utilisée, et le circuit logique associé le cas échéant. Un indicateur binaire précise si la connexion est active ou non, et la date de création est automatiquement horodatée.
Intégrité référentielle :
L'ensemble de ces tables est lié par des contraintes d'intégrité qui garantissent qu'un port ODF ne peut être supprimé si des cross-connexions y font référence, et qu'un brin physique ne peut être réaffecté s'il est déjà utilisé dans une liaison active. Cette rigueur assure la cohérence absolue de l'inventaire lors des opérations terrain.
7.2.3 Intégrité Référentielle et Traçabilité Bout en Bout

La valeur opérationnelle centrale de ce module réside dans la chaîne de traçabilité ininterrompue qu'il établit entre le brin physique enterré et le service logique actif, en passant par chaque équipement de terminaison interne.
Une fonction dédiée matérialise cette traçabilité en une seule requête. Voici un exemple de résultat pour un brin typique du réseau Alger-Boumerdes :
-- step_seq | object_type |           object_code                               |  description
-- ----------+-----------------+---------------------------------------------+----------------------------
--     1        | CABLE        |       FO-ALGER-ROUIBA-01              | SOUTERRAIN_PEHD
--     2        | TUBE           |   Tube-3                                                | Orange
--     3        | ODF_PORT |    ODF-SITE-DG-ALGER / P12           | ODF #5 Port 12
--     4        | CIRCUIT     |    CIR-WAN-ALGER-BOUMERDES  | IP-WAN [Active]

Cette traçabilité de bout en bout répond directement à l'exigence du cahier des charges relative à "l'identification de la succession de fibres optiques reliant un point A à un point B et le contrôle de leur état (libre, réservée, affectée, hors service) tout en y associant les services déjà connectés".

7.2.4 Plan de Brassage Numérique et Export As-Built

L'interface cartographique permet aux ingénieurs réseau, depuis n'importe quel poste client (NOC Alger ou DTLC Arzew), de consulter le plan de brassage numérique complet de chaque site terminal en sélectionnant simplement le site sur la carte :

  SITE : Direction Générale SONATRACH — Alger                                                                                        
ODF-DG-ALGER-01 (48 ports SC/APC)                                                                                                       
  ├── Port 01 → FO-ALGER-ROUIBA-01 / Tube 1 / Brin 1 [ACTIVE]                                                      
  ├── Port 02 → FO-ALGER-ROUIBA-01 / Tube 1 / Brin 2 [ACTIVE]                                                      
  ├── Port 03 → FO-ALGER-ROUIBA-01 / Tube 1 / Brin 3 [RESERVED] 
  ├── Port 04 → FO-ALGER-ROUIBA-01 / Tube 1 / Brin 4 [FREE]     
  └── ...                                                         

[Exporter Plan de Brassage PDF] [Exporter CSV]                  
Fig 7.2 / Interface de consultation du plan de brassage numérique par site
Ce plan de brassage numérique constitue la source de données pour la génération automatique des Plans As-Built relatifs à "l'emplacement des tiroirs optiques et plan de raccordement type des connecteurs dans les armoires" et "le brassage passif intermédiaire réalisé par des jarretières", conformément aux exigences de la Section III du dossier de consultation.

7.3 Fond Cartographique Raster Haute Résolution (sig_raster)

7.3.1 Problématique de la Cartographie en Milieu Air-Gapped

Dans un environnement de production strictement déconnecté d'Internet (Air-Gapped), les fonds de plan cartographiques issus de services en ligne (OpenStreetMap, Google Maps, Bing Maps) sont par définition inaccessibles. L'affichage de la carte du réseau de fibre optique sur le Mur d'images 4×4 du NOC d'Alger sans fond de plan géoréférencé rendrait l'infrastructure illisible pour les opérateurs de supervision.

La plateforme résout cette contrainte par une architecture de diffusion raster locale, entièrement autonome et déployée dans le conteneur GeoServer de production.

7.3.2 Architecture de Diffusion des Tuiles Raster Locales

Le sous-système cartographique raster s'articule autour de deux composants techniques complémentaires :
 
Fig 7.3 / Architecture de diffusion raster locale en environnement Air-Gapped
7.3.3 Structure de l'Index des Fonds de Plan Raster
Un index spatial dédié permet de gérer les dalles raster haute résolution (orthophotos) couvrant les wilayas d'Alger et de Boumerdes. Cet index enregistre pour chaque dalle :
•	Emprise géographique : La zone couverte par la dalle, définie par un polygone dans le système de coordonnées WGS84, permettant d'interroger rapidement les fonds de plan par localisation.
•	Chemin d'accès physique : L'emplacement du fichier COG (Cloud Optimized GeoTIFF) sur le volume de stockage dédié du serveur de production.
•	Date d'ingestion : L'horodatage d'ajout de la dalle dans le référentiel, facilitant la gestion des mises à jour et la traçabilité des versions.
•	Code Wilaya : Un lien vers la table de référence des wilayas, permettant de filtrer les fonds de plan par région et d'accélérer les requêtes géographiques ciblées.
Optimisations spatiales : Des index spécifiques sont créés à la fois sur la géométrie de chaque dalle (pour les recherches par zone) et sur le chemin d'accès physique (pour les opérations de lecture par GeoServer).
Intégration avec GeoServer : Cet index est directement exploité par le moteur ImageMosaic de GeoServer, qui diffuse les tuiles raster via les protocoles standardisés WMS/WMTS. Les fichiers COG stockés localement contiennent des pyramides de résolution intégrées, permettant un affichage rapide à toutes les échelles sans prétraitement supplémentaire.
7.3.4 Procédure d'Ingestion des Fonds de Plan

La procédure d'ingestion des fonds de plan raster est conçue pour être exécutée une seule fois lors de la phase de mise en service initiale, puis mise à jour ponctuellement lors de l'acquisition de nouvelles couvertures cartographiques :

1.	Préparation des fichiers : Les fichiers raster sources (format GeoTIFF) couvrant les wilayas d'Alger et de Boumerdes sont convertis au format COG (Cloud Optimized GeoTIFF) avec génération des pyramides de résolution intégrées via l'outil GDAL en mode local :

gdal_translate -of COG -co COMPRESS=DEFLATE -co BIGTIFF=YES
a.	input_alger.tif / volume_stockage_interne/raster/alger_cog.tif

2.	Copie vers le volume_stockage_interne : Les fichiers COG sont déposés dans le volume de stockage dédié sur le serveur de production, accessibles via le transfert vers le volume d'archivage interne de la VM de Backup

3.	Enregistrement dans l'index SQL : Chaque dalle est enregistrée dans sig_raster.orthophoto_index avec son emprise géographique et son chemin physique.

4.	Rechargement du store GeoServer : Le store ImageMosaic de GeoServer est rechargé via l'API REST locale (accessible uniquement depuis la VM de production interne) pour intégrer les nouvelles dalles sans interruption de service.

7.3.5 Avantages Opérationnels pour la Commission Technique

- Souveraineté Cartographique : Le fond de plan est stocké intégralement sur le volume de stockage dédié sur le serveur de production (partition isolée haute capacité) Aucune requête réseau externe n'est émise pour l'affichage cartographique, garantissant l'opérabilité totale du système même en cas d'isolement complet du site.

- Haute Résolution Terrain : Les fonds de plan raster permettent aux ingénieurs de visualiser avec précision l'environnement physique réel des câbles (routes, bâtiments, ouvrages, oueds traversés) pour localiser rapidement les zones d'intervention lors d'un incident.

- Conformité As-Built : L'utilisation de fonds cartographiques géoréférencés précis constitue le substrat indispensable à la production des Plans As-Built conformes aux exigences du cahier des charges, incluant "la description de l'environnement du réseau (cadastre, foncier, urbanisme, hydrographie, topographie)".

- Superposition Multi-Couches : L'architecture MapLibre GL JS permet la superposition dynamique et interactive de la couche raster (fond de plan) avec toutes les couches vectorielles métiers (tracés câbles, chambres, incidents, routes optiques), offrant un contexte géographique complet aux opérateurs du NOC d'Alger.

7.4 Récapitulatif des Composants Couverts par ce Chapitre :
 

CHAPITRE 8 : GESTION DES PROJETS, RÉSEAU ET ANALYSE DE CAPACITÉ

8.1 Positionnement Stratégique du Module de Planification

La supervision opérationnelle d'un réseau de fibre optique ne se limite pas à la réaction aux incidents (mode correctif). Elle exige une capacité de planification prospective permettant à la Direction Télécommunications de SONATRACH TRC d'anticiper la saturation des câbles, d'orchestrer les projets d'extension réseau et de gérer les demandes de raccordement de nouveaux sites, le tout avec une visibilité budgétaire et calendaire complète.

Ce chapitre décrit l'architecture des trois modules fonctionnels qui constituent le pilier de planification de la plateforme SIG, répondant directement aux exigences opérationnelles Req.5, Req.6 et Req.7 du cahier des charges :

- Req.5 : Analyse de capacité et prévision de la demande
- Req.6 : Gestion des demandes de raccordement
- Req.7 : Suivi de projets, diagramme de Gantt et budgets
_______________________________________

8.2 Module de Gestion des Projets d'Extension Réseau (Req.7)

8.2.1 Philosophie de la Gestion de Projet Intégrée au SIG

Contrairement aux outils de gestion de projet génériques (tableurs, logiciels autonomes), la plateforme SIG intègre nativement la dimension géographique dans le suivi des projets. Chaque projet d'extension ou de réhabilitation du réseau est associé à une géométrie PostGIS représentant son emprise territoriale, permettant de visualiser sur la carte du NOC d'Alger l'état d'avancement simultané de tous les chantiers en cours sur les axes Alger-Boumerdes.

8.2.2 Structure de Gestion des Projets Réseau

Pour assurer le suivi des travaux d'extension, de réhabilitation et de maintenance préventive sur le réseau de fibre optique (conformément aux exigences de la Direction TRC/DTLC), la plateforme déploie un module complet de gestion de projets intégré au SIG.
Table principale des projets réseau :
Cette entité centrale enregistre l'ensemble des projets d'infrastructure optique. Chaque projet est identifié par un code unique normalisé SONATRACH et un nom explicite. Le système capture :
•	Type de projet : Extension du réseau, réhabilitation d'infrastructures vieillissantes, maintenance préventive programmée, intervention d'urgence suite à une rupture, ou étude technique préalable.
•	Localisation géographique : Code de la wilaya concernée et emprise spatiale du projet (périmètre géographique couvert par les travaux), permettant une visualisation cartographique directe depuis le NOC d'Alger.
•	Calendrier prévisionnel : Dates de début et de fin planifiées, avec une contrainte d'intégrité garantissant que la date de fin ne précède jamais la date de début.
•	Suivi d'exécution : Dates réelles de début et de fin, pourcentage d'avancement (de 0 à 100%), et statut opérationnel (BROUILLON, APPROUVÉ, EN_COURS, EN_ATTENTE, TERMINÉ, ANNULÉ).
•	Gouvernance : Nom du chef de projet et entité contractante (par défaut SONATRACH/TRC/DTLC).
Lignes budgétaires par projet :
Cette table permet le suivi financier détaillé de chaque projet, en distinguant les enveloppes CAPEX (investissement) et OPEX (fonctionnement). Chaque ligne budgétaire est caractérisée par :
•	Intitulé de la ligne : Description claire de la dépense (ex: "Fourniture câble 96 brins axe Alger-Boumerdes").
•	Catégorie budgétaire : Classement par nature de dépense (TRAVAUX_CIVILS, FOURNITURES, MAIN_D'ŒUVRE, ÉQUIPEMENTS, ÉTUDES, RÉSERVE_IMPREVUS, AUTRE).
•	Montants : Prévisionnel et réalisé, exprimés en DZD (Dinara Algérien), permettant un suivi dérivé de la consommation budgétaire en temps réel.
Jalons séquentiels (base du diagramme de Gantt) :
Cette table constitue le socle technique du diagramme de Gantt projeté sur les écrans de supervision. Chaque projet se voit associé une séquence ordonnée de jalons qui jalonnent son cycle de vie :
•	Types de jalons : DÉMARAGE, LIVRAISON, INSPECTION, PAIEMENT, CLÔTURE.
•	Dates : Date planifiée et, le cas échéant, date réelle de réalisation.
•	Avancement : Indicateur binaire précisant si le jalon a été atteint ou non.
•	Ordre séquentiel : Numéro d'ordre garantissant la séquence chronologique des étapes (1, 2, 3, etc.).
Intégration avec le SIG cartographique :
L'emprise géographique stockée dans la table des projets permet une visualisation directe sur la carte du NOC d'Alger : chaque projet est représenté par un polygone coloré (par exemple : bleu pour les projets en cours, vert pour les terminés, orange pour les en attente). Un clic sur le polygone affiche une fiche récapitulative incluant l'avancement, le budget consommé et les jalons clés, offrant ainsi aux superviseurs une vue macroscopique de l'activité de déploiement sur l'ensemble des wilayas d'Alger et Boumerdes.

8.2.3 Diagramme de Gantt Natif (Vue de Planification)
Pour répondre à l'exigence de visualisation temporelle des projets (diagramme de Gantt) sur le mur d'images du NOC d'Alger et les postes clients d'Arzew, la plateforme expose une vue analytique dédiée.
Principe de la vue Gantt :
Cette vue agrège les données des projets et de leurs jalons séquentiels pour produire une représentation temporelle directement exploitable par l'interface React.js. Pour chaque jalon d'un projet, elle calcule :
•	La date prévue (planifiée contractuellement)
•	La date réalisée (effective, renseignée par le chef de projet)
•	Le statut d'avancement déterminé automatiquement selon les règles suivantes :
o	TERMINÉ : si le jalon a été atteint (date réalisée renseignée)
o	EN_RETARD : si la date prévue est dépassée et que le jalon n'est pas encore atteint
o	AUJOURD_HUI : si la date prévue correspond à la date courante
o	À_VENIR : si la date prévue est dans le futur
•	Le décalage en jours par rapport au début prévu du projet (exprimé en nombre de jours depuis la date de lancement)
•	L'ordre séquentiel : chaque jalon est positionné dans l'ordre chronologique des étapes du projet (1, 2, 3, etc.)
Exemple de rendu pour un projet d'extension sur l'axe Rouiba-Boudouaou :
 
Fig 8.1 / Exemple de diagramme de Gantt généré nativement par la plateforme SIG
Intégration avec l'interface cartographique :
Le frontend React.js consomme cette vue pour afficher un diagramme de Gantt interactif. Chaque projet peut être sélectionné directement depuis la carte (par son emprise géographique), déclenchant l'affichage de son planning détaillé sur une zone dédiée du mur d'images 4×4. Les jalons en retard apparaissent colorés en rouge, alertant instantanément les superviseurs du NOC d'Alger d'éventuels dérapages sur les projets critiques de l'axe Alger-Boumerdes.
8.2.4 Vue de Synthèse Projets avec Suivi Budgétaire

La vue vw_projects_summary consolide en temps réel l'état de l'ensemble du portefeuille de projets de SONATRACH TRC, incluant le taux de consommation budgétaire et les jours de retard éventuels :

-- Indicateurs clés retournés par la vue :
-- total_budget_planned_dzd        : Budget total planifié en DZD HT
-- total_budget_actual_dzd           : Dépenses réelles à date
-- budget_consumed_pct               : Taux de consommation budgétaire (%)
-- total_milestones                         : Nombre total de jalons
-- achieved_milestones                  : Jalons atteints
-- delay_days                                 : Jours de retard par rapport au planning contractuel



8.3 Module d'Analyse de Capacité et Prévision de la Demande (Req.5)

8.3.1 Problématique de la Saturation Réseau

L'un des risques opérationnels majeurs pour SONATRACH TRC est la saturation progressive de la capacité des câbles de fibre optique, susceptible de bloquer toute nouvelle demande de raccordement et de compromettre la continuité des services télécoms inter-sites. La plateforme SIG adresse ce risque par un système d'alerte proactive à double niveau.

8.3.2 Système d'Alertes de Capacité  par Câble
Pour anticiper les risques de saturation du réseau optique et garantir la disponibilité des ressources pour les nouveaux services (SCADA, liaisons inter-sites, etc.), la plateforme intègre un système de surveillance proactive de la capacité des câbles.
Profil de seuils par câble :
Chaque câble du réseau se voit attribuer un profil de seuils personnalisable en fonction de sa criticité et de son taux d'occupation actuel. Ce profil définit :
•	Seuil d'alerte précoce : Un pourcentage d'occupation (ex: 80%) au-delà duquel le système émet une alerte orange, signalant que la capacité résiduelle devient limitée et qu'une planification d'extension doit être envisagée.
•	Seuil d'alerte critique : Un pourcentage plus élevé (ex: 90%) déclenchant une alerte rouge, indiquant une saturation imminente nécessitant une action rapide (réaffectation de brins, montée en puissance, ou nouveau tirage de câble).
•	Brins de réserve : Un nombre minimal de brins (ex: 2) à maintenir disponibles en permanence pour les interventions d'urgence ou les dépannages critiques. Le système surveille que ce stock de sécurité n'est jamais entamé.
•	Activation de la surveillance : Un indicateur permettant d'activer ou désactiver temporairement les alertes pour un câble donné (ex: lors de travaux programmés connus).
Déclenchement automatique des alertes :
Un mécanisme automatique interne surveille en continu l'évolution du statut des brins (LIBRE, OCCUPÉ, DÉFECTUEUX, RÉSERVÉ). Dès qu'une modification impacte le taux d'occupation (ex: affectation d'un nouveau service, mise hors service d'un brin défectueux), le système recalcule instantanément le pourcentage d'occupation effective.
Si l'un des seuils configurés est franchi (alerte orange, alerte rouge, ou réserve entamée), une alerte est automatiquement générée et inscrite dans le journal des alertes de capacité.
Remontée d'information au NOC :
Les alertes actives sont immédiatement visibles sur le mur d'images 4×4 du centre de supervision d'Alger :
•	Code couleur : Le câble concerné s'affiche en orange (alerte précoce) ou en rouge clignotant (alerte critique) sur la cartographie
•	Détail contextuel : Un clic sur le câble affiche le taux d'occupation exact, le nombre de brins disponibles et la recommandation (ex: "Planifier extension - 5 brins restants sur 48")
•	Notification superviseur : Une notification s'affiche sur le tableau de bord des superviseurs pour les seuils critiques
Valeur ajoutée pour SONATRACH :
Ce système d'alerte de capacité permet à la Direction TRC/DTLC de :
•	Anticiper les besoins d'extension avant que la saturation n'impacte les nouveaux déploiements
•	Préserver des brins de réserve pour les interventions d'urgence (rupture, dépannage prioritaire)
•	Prioriser les projets d'investissement (CAPEX) sur les câbles les plus saturés
•	Visualiser en temps réel sur la carte l'état de santé capacitif de tout l'axe Alger-Boumerdes



Le cycle de détection et d'alerte automatique fonctionne comme suit :

 Fig 8.2 / Cycle de détection et d'alerte automatique de saturation capacité

8.3.3 Module de Prévision de la Demande (Demand Forecasting)
Au-delà de la surveillance réactive des seuils d'occupation, la plateforme intègre un moteur de prévision permettant d'estimer la date future de saturation de chaque câble. Cette capacité offre à la direction technique de SONATRACH une fenêtre d'anticipation pour déclencher les projets d'extension avant que la saturation ne soit effective.
Principe de fonctionnement :
Pour chaque câble du réseau, le système analyse l'historique des affectations de brins (évolution du taux d'occupation dans le temps) et projette cette tendance dans le futur selon différents horizons (3 mois, 6 mois, 12 mois, 24 mois). Le calcul s'appuie sur une modélisation linéaire simple mais robuste, adaptée à la croissance progressive des besoins en connectivité observée sur les axes stratégiques.


Indicateurs produits pour chaque câble :
•	Taux d'occupation actuel : Pourcentage de brins actifs ou réservés par rapport au total (hors brins défectueux), mesuré au moment du calcul.
•	Taux d'occupation prévisionnel : Estimation du taux d'occupation à l'horizon choisi (ex: dans 12 mois), basée sur la tendance historique.
•	Date d'atteinte du seuil d'avertissement (80%) : Estimation de la date à laquelle le câble franchira le premier seuil d'alerte orange, signalant qu'il est temps de planifier une extension.
•	Date d'atteinte du seuil critique (90%) : Estimation de la date à laquelle le câble atteindra l'alerte rouge, indiquant une action urgente nécessaire.
•	Date de saturation totale : Estimation du moment où il n'y aura plus aucun brin disponible (100% d'occupation), correspondant à la date butoir avant rupture de service pour tout nouveau besoin.
•	Niveau de confiance : Indicateur de fiabilité de la prévision (exprimé en pourcentage), reflétant la stabilité de la tendance historique.


Exemple de sortie pour le câble FO-ALGER-ROUIBA-01 :
 
Fig 8.3 / Exemple de rapport de prévision de capacité généré par la plateforme
Interprétation : Le câble FO-ALGER-ROUIBA-01 atteindra son seuil d'avertissement (80%) dès mai 2026. La direction TRC doit lancer le projet d'extension avant cette date pour éviter toute contrainte sur les nouveaux déploiements.
Intégration avec la planification des projets :
Ces prévisions alimentent automatiquement le module de gestion des projets décrit en section 8.2. Lorsque la date d'atteinte du seuil critique (90%) est estimée à moins de six mois, le système génère une recommandation de projet (type "EXTENSION") et la soumet aux superviseurs du NOC d'Alger. Cette boucle de rétroaction permet à SONATRACH de passer d'une gestion réactive des pannes à une gestion proactive des ressources.
Valeur ajoutée pour la direction technique :
•	Anticipation budgétaire : Les dates de saturation estimées permettent d'inscrire les projets d'extension aux bons cycles budgétaires (CAPEX).
•	Priorisation des investissements : Les câbles avec les dates de saturation les plus proches bénéficient d'une priorité élevée.
•	Négociation avec les parties prenantes : Des données objectives (dates prévisionnelles, niveaux de confiance) étayent les demandes d'arbitrage auprès de la hiérarchie.
•	Reporting stratégique : Des tableaux de bord consolidés présentent l'évolution anticipée de la capacité sur l'ensemble de l'axe Alger-Boumerdes.

8.3.4 Vue Réseau Capacité Temps Réel 
Pour offrir aux superviseurs du NOC d'Alger une vision instantanée et synthétique de l'état d'occupation de l'ensemble du réseau optique, la plateforme expose une vue analytique consolidée. Cette vue agrège en temps réel les données d'inventaire des brins et les seuils configurés pour chaque câble.
Informations fournies par câble :
•	Identifiants du câble : Code unique SONATRACH et type de câble (souterrain PEHD, aérien OPGW, etc.)
•	Compteurs de brins : Nombre total de brins, nombre de brins disponibles (LIBRE), nombre de brins actifs (OCCUPÉ)
•	Taux d'occupation : Pourcentage calculé en temps réel à partir des brins actifs et réservés
Statut d'alerte capacitaire :
En fonction du taux d'occupation et des seuils personnalisés définis pour chaque câble (ou des seuils par défaut 80% / 90% si aucun profil spécifique n'existe), la vue attribue automatiquement un statut coloré :
•	OK (VERT) : L'occupation est inférieure au seuil d'avertissement (généralement < 80%). Le câble dispose d'une capacité résiduelle confortable.
•	WARNING (ORANGE) : L'occupation a dépassé le seuil d'avertissement (≥ 80%) mais reste inférieure au seuil critique. Une surveillance active est recommandée, et les nouveaux affectations doivent être examinées avec attention.
•	CRITICAL (ROUGE) : L'occupation a dépassé le seuil critique (≥ 90%). Des actions immédiates sont requises : réallocation de brins, activation de la réserve, ou lancement d'un projet d'extension.
Exploitation cartographique :
Le frontend React.js consomme cette vue pour colorer dynamiquement chaque câble sur la carte du NOC d'Alger selon son statut capacitaire. Un superviseur peut ainsi :
•	Scanner visuellement l'ensemble de l'axe Alger-Boumerdes en quelques secondes
•	Identifier les câbles sous tension (orange ou rouge) sans avoir à ouvrir de fiches détaillées
•	Accéder aux détails via un clic sur un câble pour visualiser la répartition exacte des brins (actifs, libres, réservés, défectueux)


Exemple de rendu pour l'axe Alger-Boumerdes :
 

Valeur ajoutée pour la salle de contrôle :
•	Aide à la décision : Un superviseur peut immédiatement orienter un nouveau besoin de connectivité vers un câble vert plutôt que vers un câble rouge, équilibrant ainsi la charge du réseau.
•	Détection précoce : Un câble qui passe de vert à orange signale discrètement mais clairement une tendance à surveiller.
•	Alignement standardisé : Le code couleur (VERT/ORANGE/ROUGE) est identique à celui utilisé pour les incidents réseau, réduisant la charge cognitive des opérateurs du mur d'images 4×4.


8.4 Module de Gestion des Demandes de Raccordement (Req.6)

8.4.1 Cycle de Vie d'une Demande de Raccordement

La plateforme implémente un workflow complet de gestion des demandes de raccordement de nouveaux sites au réseau fibre optique de SONATRACH. Ce workflow intègre une vérification automatique de la capacité disponible sur le chemin optimal calculé par pgRouting avant toute validation humaine :
 

8.4.2 Structure des Demandes de Raccordement (Workflow de Nouveaux Services)
Pour industrialiser le processus de raccordement de nouveaux services sur le réseau optique (SCADA, liaisons inter-sites, VLAN métiers, etc.), la plateforme déploie un module dédié de gestion des demandes, assorti d'un workflow décisionnel complet.
Enregistrement de la demande :
Chaque demande de raccordement est consignée dans un référentiel unique et se voit attribuer un numéro normalisé pour faciliter son suivi. La demande capture les informations suivantes :
•	Origine de la demande : Identité du demandeur (service émetteur, référent technique) pour assurer la traçabilité et la responsabilité.
•	Points de terminaison : Site source et site destination du nouveau service (ex: du NOC d'Alger vers le site de Boumerdes), référencés par les actifs géolocalisés dans le SIG.
•	Caractéristiques techniques : Bande passante requise (exprimée en Mbps) et type de service (SCADA, liaison MPLS, VLAN, DWDM, réseau Ethernet), permettant de qualifier les besoins.
•	Priorité et échéance : Niveau de priorité (CRITIQUE, HAUTE, MOYENNE, BASSE) et date butoir de mise en service exigée par le demandeur, guidant l'ordonnancement des travaux.


Vérification automatique de capacité :
Préalablement à toute instruction humaine, le système exécute une analyse automatique de la faisabilité technique :
•	État de la vérification : En attente, capacité suffisante, capacité partielle, aucune capacité disponible, extension requise.
•	Brins disponibles : Nombre de brins libres sur le chemin identifié entre les deux sites (source → destination), permettant d'évaluer immédiatement la faisabilité.
•	Chemin proposé : Séquence des arêtes (tronçons) empruntée par la liaison, calculée par l'algorithme de routage. Cette proposition constitue un pré-dimensionnement technique soumis à validation.
Workflow décisionnel :
Chaque demande progresse à travers un cycle de vie standardisé dont les états sont :
 
Traçabilité des transitions :
Chaque changement de statut est automatiquement journalisé dans un historique dédié, avec mention de l'opérateur ayant effectué la transition, la date et l'heure, ainsi qu'un éventuel commentaire (ex: "Rejeté - capacité insuffisante sur l'axe Boumerdes, projet d'extension nécessaire"). Cette traçabilité offre à la direction TRC une preuve d'audit complète du processus décisionnel, depuis la soumission jusqu'à la mise en service.
Valeur ajoutée pour SONATRACH :
•	Automatisation : La vérification de capacité préliminaire évite des allers-retours stériles entre les équipes
•	Transparence : Le demandeur peut suivre l'avancement de sa demande via une interface dédiée (consultation sans modification)
•	Auditabilité : Chaque décision (approbation, rejet, mise en attente) est tracée avec ses justifications
•	Arbitrage éclairé : Les demandes en attente sont présentées aux superviseurs avec leur priorité, leur échéance et les contraintes de capacité identifiées
8.4.3 Vue des Demandes de Raccordement en Attente

Pour permettre aux superviseurs du NOC d'Alger de traiter efficacement les demandes de nouveaux services, la plateforme expose une vue analytique dédiée listant en temps réel l'ensemble des demandes en attente de décision. Cette vue est directement consultable depuis l'interface cartographique et peut être projetée sur une zone dédiée du mur d'images 4×4.

Informations fournies par demande :
 

Tri et priorisation :
Les demandes sont automatiquement ordonnancées selon deux critères combinés :
1.	Priorité décroissante : Les demandes CRITIQUE apparaissent en premier, suivies des HAUTE, MOYENNE et BASSE
2.	Échéance calendaire : À priorité égale, les demandes avec la date butoir la plus proche sont affichées en tête
Intégration cartographique :
Chaque demande peut être visualisée sur la carte du NOC :
•	Un clic sur le site source ou destination affiche la demande correspondante
•	Les demandes en attente sont matérialisées par une icône spécifique (ex: point d'interrogation orange)
•	La couleur évolue en fonction de l'urgence (rouge si J-0 ou dépassé, orange si J-3, jaune si J-7)
Actions possibles depuis la vue :
Depuis cette liste, un superviseur peut :
•	Consulter le détail de la demande (caractéristiques techniques, vérification de capacité)
•	Accepter la demande (déclenche la création d'un ordre de travail ou d'un projet)
•	Rejeter la demande (avec obligation de saisir un motif)
•	Mettre en attente (avec saisie d'un motif et d'une date de réévaluation)
•	Visualiser le chemin proposé sur la carte (tracé en surbrillance)
Exemple de rendu :
 
Valeur ajoutée pour le centre de supervision :
•	Réactivité : Les demandes critiques et urgentes ne peuvent pas être ignorées (tri automatique)
•	Visibilité : Les goulots d'étranglement capacitifs sont immédiatement identifiables
•	Traçabilité : Chaque décision (acceptation, rejet, mise en attente) est enregistrée avec son motif
•	Aide à la décision : La vérification automatique de capacité guide le superviseur dans son arbitrage

8.5 Récapitulatif de Couverture des Exigences

 

L'ensemble de ces modules s'exécute intégralement en environnement Air-Gapped, sans aucune dépendance à des outils de gestion de projet externes ou à des services cloud, garantissant à SONATRACH TRC/DTLC une autonomie opérationnelle et décisionnelle totale sur la planification de l'évolution de son réseau de fibre optique sur les axes Alger et Boumerdes.












CHAPITRE 9 : TABLEAUX DE BORD DÉCISIONNELS, KPI ET CARTOGRAPHIE THERMIQUE DES INCIDENTS

9.1 Vision Stratégique du Système d'Aide à la Décision

La plateforme SIG de SONATRACH TRC ne constitue pas uniquement un outil de cartographie et de gestion opérationnelle des incidents. Elle se positionne également comme un système d'aide à la décision (SAD) à destination de la Direction Télécommunications, capable de transformer les données brutes du réseau (millions de relevés OTDR, historiques d'incidents, cycles de maintenance) en indicateurs de performance exploitables, visualisés en temps réel sur le Mur d'images 4×4 du NOC d'Alger et sur les trois postes de la DTLC Arzew.

Ce chapitre décrit l'architecture du module analytique central de la plateforme, couvrant les exigences Req.3 et Req.4 du cahier des charges :

- Req.3 : Création d'indicateurs utiles pour la planification du réseau et les actions de maintenance
- Req.4 : Identification des zones à fortes perturbations et estimation de la maintenance préventive

9.2 Bibliothèque des Indicateurs de Performance (KPI) — Req.3

9.2.1 Architecture du Système KPI

Le système KPI repose sur une architecture en trois couches distinctes garantissant à la fois la richesse sémantique des indicateurs et la performance de leur calcul en environnement Air-Gapped :

 
Fig 9.1 / Architecture en trois couches du système KPI
9.2.2 Les 8 Indicateurs Métiers Prédéfinis

La bibliothèque KPI intégrée à la plateforme couvre l'intégralité du périmètre opérationnel du réseau fibre optique de SONATRACH :

 
Fig 9.2 / Bibliothèque des 8 KPI métiers avec seuils d'alerte

9.2.3 Système de Pilotage par Indicateurs Clés (KPI)
Pour permettre à la direction TRC/DTLC de piloter objectivement la performance du réseau de fibre optique, la plateforme intègre un système complet de mesure et de suivi des indicateurs clés de performance (KPI), couvrant aussi bien les aspects techniques (qualité optique, disponibilité) que les aspects opérationnels (délais d'intervention, maintenance).
Définitions des indicateurs (référentiel métier) :
Un référentiel central liste l'ensemble des KPI suivis par SONATRACH. Chaque indicateur est défini par :
•	Identifiant et libellé : Code unique et nom explicite en français et en arabe (ex: MTTR_H – "Temps moyen de réparation en heures")
•	Unité de mesure : Heures, pourcentage, nombre d'incidents, etc.
•	Objectif cible : Valeur à atteindre (ex: MTTR < 4 heures)
•	Seuils d'alerte : Valeurs déclenchant un avertissement (seuil orange) ou une alerte critique (seuil rouge), avec un indicateur précisant si la performance souhaitée est "plus grand est mieux" (ex: disponibilité) ou "plus petit est mieux" (ex: temps de réparation)
•	Périmètre d'application : Indicateur global (réseau entier), par câble, par wilaya, par équipe terrain, ou toutes les granularités
Historique des mesures (snapshots périodiques) :
Le système calcule automatiquement chaque KPI selon des fréquences paramétrables (quotidienne, hebdomadaire, mensuelle, trimestrielle). Chaque snapshot enregistre :
•	La valeur mesurée pour la période considérée
•	Le statut de performance (OK, WARNING, CRITICAL, INCONNU) déterminé par comparaison avec les seuils configurés
•	Les dimensions d'analyse (câble, wilaya, équipe) permettant des rapports par entité
Cette stratification garantit une traçabilité historique complète et permet d'établir des tendances (ex: dégradation progressive du MTTR sur l'axe Alger-Boumerdes).
Recommandations préventives générées automatiquement :
Lorsqu'un KPI dégradé est détecté (ex: MTTR en zone rouge, taux d'occupation dépassant 85% sur un câble), le système génère automatiquement des recommandations d'action préventive :
•	Type de recommandation : Test OTDR, inspection terrain, contrôle d'épissure, nettoyage, montée en capacité, remplacement de câble, inspection de chambre
•	Priorité : CRITIQUE, HAUTE, MOYENNE, BASSE – fonction de la sévérité de l'écart et de la criticité de l'actif
•	Contenu : Titre explicite et description détaillée de l'action recommandée (ex: *"Câble FO-ALGER-ROUIBA-01 : taux d'occupation à 87% – prévoir extension sous 3 mois"*)
•	Date butoir : Date recommandée pour réaliser l'action, calculée en fonction de l'urgence
•	Cycle de vie : La recommandation peut être acceptée (et génère alors automatiquement un ordre de travail), rejetée (avec motif), ou marquée comme réalisée. Seules les recommandations ouvertes (OPEN) remontent au tableau de bord des superviseurs.
Valeur ajoutée pour la direction technique :
•	Objectivation des décisions : Les actions ne reposent plus sur l'intuition mais sur des écarts mesurés par rapport à des objectifs prédéfinis
•	Reporting standardisé : La direction TRC peut produire des bilans périodiques avec les mêmes indicateurs d'un mois à l'autre
•	Anticipation des défaillances : La détection d'un KPI dégradé avant panne permet une intervention programmée plutôt qu'une réparation d'urgence
•	Alignement avec la politique qualité : Les KPI définis peuvent être alignés sur les engagements contractuels ou les normes internes SONATRACH

9.2.4 Calcul Périodique Automatique des KPI .

Pour garantir la fraîcheur des indicateurs sans mobiliser les équipes, le calcul des KPI est entièrement automatisé et s'exécute sans aucune intervention humaine.
Déclenchement périodique :
Un ordonnanceur interne à la machine virtuelle de production déclenche automatiquement la fonction de calcul selon des calendriers préconfigurés :
•	Calcul mensuel : Exécuté le premier jour de chaque mois, produisant les bilans de performance du mois écoulé
•	Calcul hebdomadaire (optionnel) : Pour les indicateurs nécessitant un suivi plus fin (ex: tendance des incidents)
•	Calcul à la demande : Un superviseur peut également déclencher un calcul manuel depuis l'interface d'administration
Indicateurs automatiquement mis à jour :
La fonction calcule et inscrit dans l'historique des snapshots les indicateurs suivants :
•	Disponibilité réseau : Pourcentage de temps où le réseau a été opérationnel sur les 30 derniers jours, calculé à partir des durées d'indisponibilité enregistrées dans les incidents.
•	Temps moyen de réparation (MTTR) : Durée moyenne écoulée entre la détection et la résolution des incidents, exprimée en heures, reflétant l'efficacité des équipes terrain.
•	Autres KPI configurés : Tous les indicateurs définis dans le référentiel (taux d'occupation des câbles, conformité OTDR, etc.) sont également rafraîchis selon leur périodicité propre.
Classification automatique :
Après calcul, chaque valeur est comparée aux seuils cibles, d'avertissement et critiques définis pour l'indicateur. Le statut (OK, WARNING, CRITICAL) est automatiquement attribué, permettant une lecture immédiate de la performance sans interprétation supplémentaire.
Fonctionnement en environnement Air-Gapped :
L'ensemble de ces calculs s'effectue localement, sans aucun appel à des services externes (API météo, librairies cloud, etc.). Le job Cron interne est configuré une seule fois lors du déploiement initial et ne nécessite ni connexion sortante ni maintenance récurrente.


 
9.2.5 Vue KPI Temps Réel pour le Mur d'Images 4×4
Pour les indicateurs qui nécessitent une fraîcheur extrême (disponibilité réseau, incidents ouverts, taux d'occupation instantané), la plateforme expose une vue temps réel qui consolide les métriques calculées dynamiquement, sans attendre le prochain snapshot périodique. Cette vue alimente directement le tableau de bord projeté sur le mur d'images 4×4 du NOC d'Alger.
Indicateurs temps réel disponibles :
 
Exploitation sur le mur d'images :
Les valeurs sont affichées sur une zone dédiée de la matrice vidéo (généralement la barre latérale droite ou la bandeau supérieur) avec :
•	Indicateurs quantitatifs : Valeur numérique et unité (ex: 99,8%)
•	Jauges visuelles : Barre de progression colorée (vert → orange → rouge) selon le niveau de performance
•	Tendance : Flèche montante ou descendante par rapport au mois précédent
Seuils d'alerte temps réel :
Lorsqu'un indicateur franchit un seuil critique (ex: disponibilité descendant sous 99%, MTTR dépassant 4 heures), la cellule correspondante clignote en rouge sur le mur d'images et une notification optionnelle peut être envoyée aux superviseurs (affichée en superposition sur la carte).
Indépendance Air-Gapped :
Tous les calculs sont effectués localement par la base de données PostgreSQL, sans aucun appel à des services cloud ou à des API externes. La vue s'appuie uniquement sur les données déjà présentes dans le système (incidents, brins, câbles), garantissant un fonctionnement autonome et une latence minimale (réponse typique < 100 ms).
Valeur ajoutée pour la salle de contrôle :
•	Pilotage à vue : En un coup d'œil, les superviseurs savent si le réseau est sous contrôle ou si des actions sont requises
•	Réactivité : Une dégradation récente (ex: disponibilité en baisse) est visible immédiatement, pas seulement au prochain rapport mensuel
•	Alignement avec le code couleur : Le vert/orange/rouge des KPI reprend la même sémantique que les câbles sur la carte, réduisant la charge cognitive

9.3 Cartographie Thermique des Zones à Risque (Heatmap) — Req.4

9.3.1 Principe de la Cartographie Thermique des Incidents

L'identification des zones géographiques à fortes perturbations sur le réseau fibre optique de SONATRACH est une exigence explicite du cahier des charges. La plateforme implémente un moteur de cartographie thermique (Heatmap) basé sur un cache de grille géospatiale précalculé, permettant l'affichage instantané des zones à risque sur la carte du NOC d'Alger sans calcul à la volée lors de la consultation.




9.3.2 Architecture du Moteur Heatmap

La valeur opérationnelle du module Heatmap réside dans la dissociation stricte entre la phase de calcul (périodique, nocturne, non-intrusive) et la phase d'affichage (instantanée, fluide, 60 FPS sur le Video Wall) :
 Fig 9.3 / Architecture du moteur Heatmap : dissociation calcul / affichage
9.3.3 Structure du Cache Heatmap
Le cache de la cartographie thermique repose sur une grille géospatiale où chaque cellule (d'environ 1 km²) agrège les incidents survenus dans son périmètre. Pour chaque période analysée (semaine, mois, trimestre, année), le système enregistre :
•	Localisation : Coordonnées du centre de la cellule et code unique de la dalle
•	Compteurs d'incidents : Nombre total d'incidents, ventilé par type (coupure totale, affaiblissement, vandalisme, travaux tiers)
•	Performance de résolution : Durée moyenne de réparation (heures) et niveau de sévérité maximal
•	Score thermique : Valeur normalisée entre 0 et 1 déterminant l'intensité de la couleur sur la carte (vert → rouge)
•	Filtrage géographique : Code de la wilaya pour restreindre l'analyse à une zone spécifique
Des index optimisés garantissent une interrogation rapide par localisation et par niveau de criticité.



9.3.4 Enrichissement Contextuel par Facteurs de Risque
Pour affiner la précision des prévisions de maintenance, la plateforme associe à chaque incident des facteurs contextuels explicatifs :
•	Météorologiques (WEATHER) : Pluies, tempêtes, canicule
•	Travaux tiers (EXCAVATION_WORKS) : Terrassements, chantiers à proximité
•	Zone à risque (VANDALISM_RISK_ZONE) : Actes de malveillance récurrents
•	Vieillissement technique (AGING_CABLE) : Câble en fin de vie
•	Proximité routière (HIGH_TRAFFIC_ROAD) : Axe à fort trafic
•	Risque inondation (FLOODING_RISK) : Zone inondable
Chaque facteur est accompagné d'une contribution estimée à la sévérité de l'incident.
Déclenchement de recommandations préventives : La combinaison d'un câble vieillissant (AGING_CABLE), situé dans une zone rouge du Heatmap et sur un axe routier fréquenté (HIGH_TRAFFIC_ROAD) génère automatiquement une recommandation de remplacement de câble de priorité CRITIQUE dans le tableau des recommandations.
9.3.5 Vue des Zones à Fortes Perturbations (Hotspots)
La plateforme expose une vue dynamique listant les 20 cellules géographiques présentant le score thermique le plus élevé pour la période récente (mois glissant). Ces zones critiques sont automatiquement affichées sur la carte du NOC d'Alger avec, pour chacune :
•	Localisation précise : Point géographique central de la cellule
•	Volume d'incidents : Nombre total d'événements enregistrés
•	Ventilation par type : Coupures totales, affaiblissements, actes de vandalisme
•	Performance de résolution : Durée moyenne de réparation dans cette zone (heures)
•	Score thermique : Niveau de risque normalisé entre 0 et 1
•	Wilaya : Rattachement administratif
Cette vue alimente directement la couche superposée sur la carte du Video Wall 4×4, permettant aux superviseurs d'identifier immédiatement les secteurs nécessitant une attention prioritaire.











9.4 Tableau de Bord Étendu du NOC d'Alger 

9.4.1 Composition du Tableau de Bord Unifié

La   vue vw_dashboard_extended   constitue le panneau de contrôle central de la plateforme, agrégé en une seule requête et affiché en permanence sur le mur d'images 4×4 du NOC d'Alger. Elle présente en temps réel :
 

Ces indicateurs sont rafraîchis en temps réel et servent de support immédiat aux décisions de supervision (priorisation des interventions, déclenchement d'urgences, arbitrages capacitaires).











9.4.2 Disposition sur le Mur d'Images 4×4 du NOC d'Alger

Le tableau de bord étendu est organisé en zones fonctionnelles distinctes sur la surface d'affichage du Video Wall, selon la disposition suivante :
 Fig 9.4 / Disposition fonctionnelle des zones d'affichage sur le Mur d'images 4×4
"Chaque zone peut être agrandie en plein écran par un opérateur (ex: passer la Heatmap en zone principale lors d'une analyse de crise), les autres zones basculant temporairement en mode miniature."
9.5 Récapitulatif de Couverture des Exigences

 
Ce module d'intelligence analytique transforme la plateforme SIG de SONATRACH en un véritable outil d'aide à la décision stratégique.

