-- Sur la base de démonstration après data.sql. Exécuter dans le client interactif.
-- Sept erreurs attendues. Si le client s'arrête, lancer ROLLBACK dans la même session.
START TRANSACTION;
-- 1. Catégorie en double (1062)
INSERT INTO categorie (nom) VALUES ('Fleurs');
-- 2. Prix négatif (3819)
INSERT INTO plante (nom,prix_vente,stock,seuil_alerte,categorie_id) VALUES ('Test A',-1,1,0,1);
-- 3. Stock négatif (3819)
INSERT INTO plante (nom,prix_vente,stock,seuil_alerte,categorie_id) VALUES ('Test B',10,-1,0,1);
-- 4. Catégorie inexistante (1452)
INSERT INTO plante (nom,prix_vente,stock,seuil_alerte,categorie_id) VALUES ('Test C',10,1,0,999);
-- 5. Email en double (1062)
INSERT INTO client (nom,ville,numero_telephone,email) VALUES ('Test','Fes','0600000098','salma@example.com');
-- 6. Quantité nulle sur une paire encore libre (3819)
INSERT INTO ligne_commande (commande_id,plante_id,quantite,prix_unitaire) VALUES (1,2,0,18);
-- 7. Catégorie utilisée (1451)
DELETE FROM categorie WHERE id = 1;
ROLLBACK;
