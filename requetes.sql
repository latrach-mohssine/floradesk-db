-- 1. Quelles plantes appartiennent à chaque catégorie ?
SELECT p.nom, c.nom AS categorie, p.prix_vente, p.stock
FROM plante p JOIN categorie c ON c.id = p.categorie_id
ORDER BY c.nom, p.nom;

-- 2. Quelles plantes ont atteint ou dépassé le seuil d'alerte à la baisse ?
SELECT nom, stock, seuil_alerte FROM plante
WHERE stock <= seuil_alerte ORDER BY stock, nom;

-- 3. Quelle est la valeur du stock au prix de vente ?
SELECT SUM(stock * prix_vente) AS valeur_stock FROM plante;

-- 4. Combien de plantes par catégorie, y compris les catégories vides ?
SELECT c.id, c.nom, COUNT(p.id) AS nb_plantes
FROM categorie c LEFT JOIN plante p ON p.categorie_id = c.id
GROUP BY c.id, c.nom ORDER BY c.id;

-- 5. Quelles plantes ne figurent dans aucune commande, même annulée ?
SELECT p.id, p.nom FROM plante p
LEFT JOIN ligne_commande l ON l.plante_id = p.id
WHERE l.commande_id IS NULL;

-- 6. Quels clients n'ont passé aucune commande ?
SELECT c.nom, c.email FROM client c
LEFT JOIN commande co ON co.client_id = c.id WHERE co.id IS NULL;

-- 7. Qui fournit chaque plante et à quel prix ?
SELECT p.nom AS plante, f.nom AS fournisseur, pf.prix_achat
FROM plante_fournisseur pf JOIN plante p ON p.id = pf.plante_id
JOIN fournisseur f ON f.id = pf.fournisseur_id
ORDER BY p.nom, pf.prix_achat;

-- 8. Quelle est la meilleure offre par plante, ex aequo inclus ?
SELECT p.nom AS plante, f.nom AS fournisseur, pf.prix_achat
FROM plante_fournisseur pf JOIN plante p ON p.id = pf.plante_id
JOIN fournisseur f ON f.id = pf.fournisseur_id
WHERE pf.prix_achat = (SELECT MIN(x.prix_achat) FROM plante_fournisseur x
                       WHERE x.plante_id = pf.plante_id)
ORDER BY p.nom;

-- 9. Quelles plantes ont plusieurs fournisseurs ?
SELECT p.id, p.nom, COUNT(*) AS nb_fournisseurs
FROM plante p JOIN plante_fournisseur pf ON pf.plante_id = p.id
GROUP BY p.id, p.nom HAVING COUNT(*) > 1;

-- 10. Quelles commandes sont en attente et pour qui ?
SELECT co.id, co.date_commande, c.nom, c.ville
FROM commande co JOIN client c ON c.id = co.client_id
WHERE co.statut = 'pending' ORDER BY co.date_commande;

-- 11. Quel est le total de chaque commande, quel que soit son statut ?
SELECT co.id, co.statut, SUM(l.quantite * l.prix_unitaire) AS total
FROM commande co JOIN ligne_commande l ON l.commande_id = co.id
GROUP BY co.id, co.statut ORDER BY co.id;

-- 12. Quel chiffre d'affaires livré par ville ?
SELECT c.ville, SUM(l.quantite * l.prix_unitaire) AS ca
FROM client c JOIN commande co ON co.client_id = c.id
JOIN ligne_commande l ON l.commande_id = co.id
WHERE co.statut = 'delivered' GROUP BY c.ville ORDER BY ca DESC;

-- 13. Quelles sont les trois plantes les plus vendues en quantité livrée ?
SELECT p.id, p.nom, SUM(l.quantite) AS unites
FROM plante p JOIN ligne_commande l ON l.plante_id = p.id
JOIN commande co ON co.id = l.commande_id
WHERE co.statut = 'delivered' GROUP BY p.id, p.nom
ORDER BY unites DESC, p.id LIMIT 3;

-- 14. Quel prix moyen de vente par catégorie non vide ?
SELECT c.id, c.nom, ROUND(AVG(p.prix_vente),2) AS prix_moyen
FROM categorie c JOIN plante p ON p.categorie_id = c.id GROUP BY c.id, c.nom;

-- 15. Combien de commandes par statut ?
SELECT statut, COUNT(*) AS nombre FROM commande GROUP BY statut;

-- 16. Créer et consulter une vue des stocks critiques.
CREATE OR REPLACE VIEW v_stock_critique AS
SELECT id, nom, stock, seuil_alerte FROM plante WHERE stock <= seuil_alerte;
SELECT * FROM v_stock_critique ORDER BY id;

-- 17. Ajouter un client fictif dans une transaction de démonstration.
START TRANSACTION;
INSERT INTO client (nom, ville, numero_telephone, email)
VALUES ('Demo','Rabat','0600000099','demo-floradesk@example.com');
SET @demo_id = LAST_INSERT_ID();
SELECT * FROM client WHERE id = @demo_id;

-- 18. Modifier sa ville.
UPDATE client SET ville = 'Fes' WHERE id = @demo_id;
SELECT * FROM client WHERE id = @demo_id;

-- 19. Supprimer le client de démonstration et vérifier son absence.
DELETE FROM client WHERE id = @demo_id;
SELECT COUNT(*) AS restant FROM client WHERE id = @demo_id;
ROLLBACK;
