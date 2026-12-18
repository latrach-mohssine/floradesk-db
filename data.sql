-- Base neuve uniquement. Les identifiants commencent à 1.
SET NAMES utf8mb4;
START TRANSACTION;
INSERT INTO categorie (nom) VALUES
('Fleurs'),
('Arbustes'),
('Cactus'),
('Aromatiques'),
('Orchidees');

INSERT INTO plante (nom, prix_vente, stock, seuil_alerte, categorie_id) VALUES
('Rose',25.50,100,10,1),
('Tulipe',18,4,5,1),
('Lys',32,0,6,1),
('Dahlia',24,12,4,1),
('Hibiscus',65,5,5,2),
('Laurier',55,21,5,2),
('Buis',45,17,4,2),
('Camelia',90,9,3,2),
('Opuntia',40,18,5,3),
('Mammillaria',35,2,4,3),
('Cereus',70,14,4,3),
('Menthe',10,55,10,4),
('Basilic',12,25,5,4),
('Thym',15,30,6,4),
('Romarin',20,8,3,4);

INSERT INTO fournisseur (nom, numero_telephone, ville) VALUES
('Atlas Vert','0500000001','Agadir'),
('Jardin Bleu','0500000002','Rabat'),
('Oasis Sud','0500000003','Marrakech'),
('Herbes du Rif','0500000004','Tanger');

INSERT INTO plante_fournisseur (plante_id, fournisseur_id, prix_achat) VALUES
(1,1,12.50),
(1,2,11.00),
(2,2,9),
(3,1,18),
(4,1,12),
(5,1,35),
(6,2,30),
(7,2,25),
(8,2,50),
(9,3,19),
(10,3,17),
(11,3,42),
(12,4,4),
(12,1,5),
(13,4,6),
(14,4,7),
(15,4,9);

INSERT INTO client (nom, ville, numero_telephone, email) VALUES
('Salma','Rabat','0600000001','salma@example.com'),
('Yassine','Agadir','0600000002','yassine@example.com'),
('Ines','Rabat','0600000003','ines@example.com'),
('Amine','Tanger','0600000004','amine@example.com'),
('Hajar','Fes','0600000005','hajar@example.com'),
('Omar','Marrakech','0600000006','omar@example.com'),
('Nora','Agadir','0600000007','nora@example.com'),
('Adam','Tanger','0600000008','adam@example.com');

INSERT INTO commande (client_id, date_commande, statut) VALUES
(1,'2026-11-01','delivered'),
(2,'2026-11-02','delivered'),
(3,'2026-11-04','canceled'),
(4,'2026-11-06','delivered'),
(5,'2026-11-10','pending'),
(6,'2026-11-13','delivered'),
(7,'2026-11-18','pending'),
(1,'2026-12-01','delivered'),
(2,'2026-12-03','canceled'),
(1,'2026-12-08','pending');

INSERT INTO ligne_commande (commande_id, plante_id, quantite, prix_unitaire) VALUES
(1,1,2,24.00),
(1,12,3,10),
(2,5,2,65),
(2,6,1,55),
(3,3,1,32),
(4,7,2,45),
(4,8,1,90),
(5,2,2,18),
(5,4,1,24),
(6,9,4,40),
(6,10,1,35),
(7,11,1,70),
(7,13,3,12),
(8,1,6,25.50),
(8,14,2,15),
(9,2,1,18),
(10,12,5,10),
(10,1,1,25.50);
COMMIT;
