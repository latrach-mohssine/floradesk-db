# FloraDesk · Base de données

**Sprint 4 · Brief 1** | MySQL 8.4 · Docker Compose · phpMyAdmin 5.2

## Le projet

La pépinière FloraDesk gérait son stock dans le navigateur de chaque utilisateur. Une base relationnelle commune permet à l’équipe de consulter les mêmes données depuis plusieurs postes, de comparer les prix des fournisseurs et de suivre les commandes des clients.

## L’ERD

![ERD](docs/erd.png)

Le diagramme représente cinq entités principales et deux tables de liaison. Le modèle ci-dessous décrit la structure cible. Pour vérifier les tables déjà créées dans une installation, exécuter `SHOW TABLES;`.

## Modèle des tables

`PK` désigne la clé primaire et `#` une clé étrangère. Lorsque deux colonnes figurent dans la même clé primaire, seule leur combinaison doit être unique.

```text
categorie (id PK, nom)
plante (id PK, nom, prix_vente, stock, seuil_alerte, #categorie_id)
fournisseur (id PK, nom, numero_telephone, ville)
client (id PK, nom, ville, numero_telephone, email)
commande (id PK, #client_id, date_commande, statut)
plante_fournisseur (#plante_id, #fournisseur_id, prix_achat)
ligne_commande (#commande_id, #plante_id, quantite, prix_unitaire)
```

### Clés primaires composées

| Table | Clé primaire | Règle |
|---|---|---|
| `plante_fournisseur` | `(plante_id, fournisseur_id)` | Un prix d’achat par couple plante–fournisseur. |
| `ligne_commande` | `(commande_id, plante_id)` | Une ligne par plante dans une commande. La quantité indique le nombre d’unités. |

### Clés étrangères

| Colonne | Référence | Rôle |
|---|---|---|
| `plante.categorie_id` | `categorie.id` | Chaque plante appartient à une seule catégorie. Une catégorie peut être vide. |
| `commande.client_id` | `client.id` | Chaque commande appartient à un seul client. Un client peut n’avoir passé aucune commande. |
| `plante_fournisseur.plante_id` | `plante.id` | Une plante peut avoir plusieurs fournisseurs. |
| `plante_fournisseur.fournisseur_id` | `fournisseur.id` | Un fournisseur peut proposer plusieurs plantes. |
| `ligne_commande.commande_id` | `commande.id` | Une commande peut regrouper plusieurs lignes. |
| `ligne_commande.plante_id` | `plante.id` | Une plante peut apparaître dans plusieurs commandes. |

## Mes choix

### Types et contraintes

- Les identifiants simples utilisent `INT AUTO_INCREMENT`. Les clés étrangères ont le même type que les identifiants référencés.
- Le téléphone reste une chaîne de caractères pour conserver le zéro initial et l’indicatif international.
- Le nom d’une catégorie et l’adresse électronique d’un client sont obligatoires et uniques. Sur `categorie.nom`, le contrôle `chk_categorie_nom` impose `CHAR_LENGTH(TRIM(nom)) > 0`. Il rejette aussi les noms composés uniquement d’espaces ordinaires.
- Les prix utilisent `DECIMAL(8,2)` pour représenter les montants au centime près. Un prix négatif est refusé.
- Le stock et le seuil d’alerte sont des entiers positifs ou nuls. Une quantité commandée doit être strictement positive.
- La date de commande utilise `DATE`. Les statuts du diagramme sont `pending`, `delivered` et `canceled`.
- La clé étrangère de la plante empêche la suppression d’une catégorie encore utilisée. Il faut d’abord réaffecter ses plantes.

### Pourquoi deux tables de liaison ?

Un fournisseur propose une rose à 12,00 DH et un autre à 14,00 DH. Le prix dépend du fournisseur et de la plante. Il appartient donc à `plante_fournisseur`.

Une commande de trois roses à 20,00 DH conserve ce prix dans `ligne_commande.prix_unitaire`. Si le prix de vente passe à 22,00 DH le lendemain, la ligne vaut toujours 60,00 DH. Le total se calcule avec `SUM(quantite * prix_unitaire)` pour chaque commande.

### Normalisation

| Forme | Application à FloraDesk |
|---|---|
| 1NF | Chaque cellule contient une seule valeur. Chaque fournisseur d’une plante occupe une ligne distincte dans la table de liaison. |
| 2NF | La quantité dépend de la commande et de la plante ensemble. Le nom de la plante dépend uniquement de son identifiant et reste dans `plante`. |
| 3NF | La commande référence le client par `client_id`. Son adresse électronique reste dans `client` pour qu’une modification ne nécessite qu’une mise à jour. |

Une clé étrangère vérifie que la ligne référencée existe. Pour garantir qu’un fournisseur propose au moins une plante, il faut aussi contrôler la présence de cette association lors de son enregistrement.

## Installer la base

### Démarrer les services

Avec Docker Desktop démarré, ouvrir PowerShell dans le dossier contenant `docker-compose.yml`.

```powershell
docker compose up -d
docker compose ps
```

Attendre que le service `db` indique `healthy`.

| Accès | Adresse |
|---|---|
| phpMyAdmin depuis le navigateur | [http://localhost:8080](http://localhost:8080) |
| MySQL depuis Windows | `127.0.0.1:3307` |
| MySQL depuis phpMyAdmin | `db:3306` |

### Charger les scripts

La configuration de développement monte le dossier du projet en lecture seule dans `/projet`. Les données MySQL sont conservées dans le volume `db_data`. Ouvrir le client MySQL depuis PowerShell et saisir le mot de passe local défini dans `docker-compose.yml`.

```powershell
docker compose exec db mysql -u root -p floradesk
```

**Attention** — Le script de reconstruction peut supprimer les tables existantes. Utiliser une base de test vide ou sauvegarder les données avant de le relancer.

Une fois les scripts disponibles à la racine du projet, exécuter dans `mysql>` le schéma, puis les données de test. En cas d’erreur, corriger le premier script avant de poursuivre.

```sql
SOURCE /projet/schema.sql
SHOW TABLES;
SOURCE /projet/data.sql
```

Le schéma complet doit créer les sept tables du modèle. Les requêtes de consultation, de modification et de reporting sont regroupées dans `requetes.sql`. Les exécuter une par une sur les données de test pour contrôler chaque résultat.

### Vérifier l’installation

```sql
SELECT DATABASE();
SHOW CREATE TABLE categorie\G
SELECT id, nom FROM categorie ORDER BY id;
```

La base active doit être `floradesk`. La définition de `categorie` doit inclure la clé primaire, l’unicité du nom et le contrôle `chk_categorie_nom`.

## Tests d’intégrité

Sur une base de test, préparer des valeurs valides pour tous les champs sauf celui testé. Chaque tentative ci-dessous doit être refusée.

| Tentative | Règle à vérifier |
|---|---|
| Insérer deux catégories portant le même nom | Unicité de `categorie.nom` |
| Ajouter une plante au prix de vente négatif | Contrôle de `prix_vente` |
| Ajouter une plante avec un stock négatif | Contrôle de `stock` |
| Associer une plante à une catégorie inexistante | Référence à `categorie.id` |
| Inscrire deux clients avec la même adresse électronique | Unicité de `client.email` |
| Ajouter une ligne de commande de quantité zéro | Contrôle de `quantite` |
| Supprimer une catégorie contenant une plante | Protection de la catégorie référencée |

Pour quitter le client, saisir `exit;`. Pour arrêter les services sans supprimer le volume de données, exécuter dans PowerShell :

```powershell
docker compose stop
```
