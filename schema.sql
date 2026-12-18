DROP TABLE IF EXISTS plante;
DROP TABLE IF EXISTS categorie;

CREATE TABLE categorie (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nom VARCHAR(50) NOT NULL UNIQUE,
    CONSTRAINT chk_categorie_nom
        CHECK (CHAR_LENGTH(TRIM(nom)) > 0)
);
CREATE TABLE plante (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nom VARCHAR(100) NOT NULL ,
    prix_vente DECIMAL(8,2) NOT NULL ,
    stock INT NOT NULL ,
    seuil_alerte INT NOT NULL,
    categorie_id INT  NOT NULL,
    CONSTRAINT chk_plante_nom 
    CHECK (CHAR_LENGTH(TRIM(nom)) > 0),
    CONSTRAINT chk_plante_prix
    CHECK (prix_vente>0),
    CONSTRAINT chk_plante_stock
    CHECK (stock>=0),
    CONSTRAINT fk_plante_categorie_id
    FOREIGN KEY(categorie_id)
    REFERENCES categorie(id),
    CONSTRAINT chk_plante_seuil_alerte 
    CHECK (seuil_alerte>=0)

);
CREATE TABLE fournisseur (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nom VARCHAR(100) NOT NULL ,
    numero_telephone VARCHAR(20) NOT NULL,
    ville VARCHAR(100) NOT NULL,
    CONSTRAINT chk_fournisseur_nom 
    CHECK (CHAR_LENGTH(TRIM(nom)) > 0),
    CONSTRAINT chk_fournisseur_numero_telephone
    CHECK (CHAR_LENGTH(TRIM(numero_telephone)) > 0),
    CONSTRAINT chk_fournisseur_ville
    CHECK (CHAR_LENGTH(TRIM(ville)) > 0)
);
CREATE TABLE plante_fournisseur (
    plante_id INT NOT NULL,
    fournisseur_id INT NOT NULL,
    prix_achat DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (plante_id , fournisseur_id ),
    CONSTRAINT fk_pf_plante
    FOREIGN KEY (plante_id)
    REFERENCES plante(id),
    CONSTRAINT fk_pf_fournisseur
    FOREIGN KEY (fournisseur_id)
    REFERENCES fournisseur(id),
CONSTRAINT chk_prix_achat
CHECK (prix_achat>0)
);
CREATE TABLE client (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nom VARCHAR(100) NOT NULL,
    ville VARCHAR(100) NOT NULL,
    numero_telephone VARCHAR(20) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,

    CONSTRAINT chk_client_nom
        CHECK (CHAR_LENGTH(TRIM(nom)) > 0),

    CONSTRAINT chk_client_ville
        CHECK (CHAR_LENGTH(TRIM(ville)) > 0),

    CONSTRAINT chk_client_telephone
        CHECK (CHAR_LENGTH(TRIM(numero_telephone)) > 0),

    CONSTRAINT chk_client_email
        CHECK (CHAR_LENGTH(TRIM(email)) > 0)
);
CREATE TABLE commande (
    id INT PRIMARY KEY AUTO_INCREMENT,
    client_id INT NOT NULL,
    date_commande DATE NOT NULL,
    statut ENUM('pending', 'delivered', 'canceled') NOT NULL,

    CONSTRAINT fk_commande_client
        FOREIGN KEY (client_id)
        REFERENCES client(id)
);
CREATE TABLE ligne_commande (
    commande_id INT NOT NULL,
    plante_id INT NOT NULL,
    quantite INT NOT NULL,
    prix_unitaire DECIMAL(8,2) NOT NULL,

    PRIMARY KEY (commande_id, plante_id),

    CONSTRAINT fk_lc_commande
        FOREIGN KEY (commande_id)
        REFERENCES commande(id),

    CONSTRAINT fk_lc_plante
        FOREIGN KEY (plante_id)
        REFERENCES plante(id),

    CONSTRAINT chk_lc_quantite
        CHECK (quantite > 0),

    CONSTRAINT chk_lc_prix_unitaire
        CHECK (prix_unitaire > 0)
);
