/* ============================================================
   URBANFIT - BDD complète selon le MCD (MySQL/MariaDB)
   ============================================================ */

DROP DATABASE IF EXISTS urbanfit;
CREATE DATABASE urbanfit CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE urbanfit;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS Constituer;
DROP TABLE IF EXISTS Commander_2;
DROP TABLE IF EXISTS Avoir_1;
DROP TABLE IF EXISTS Collaborer;
DROP TABLE IF EXISTS Acceder;
DROP TABLE IF EXISTS Reserver;
DROP TABLE IF EXISTS Permettre;

DROP TABLE IF EXISTS Livraison;
DROP TABLE IF EXISTS Paiement;

DROP TABLE IF EXISTS Avis;
DROP TABLE IF EXISTS Commentaire;

DROP TABLE IF EXISTS Plannings;
DROP TABLE IF EXISTS Cours;

DROP TABLE IF EXISTS Abonnement;
DROP TABLE IF EXISTS Reduction;

DROP TABLE IF EXISTS Programme;
DROP TABLE IF EXISTS Statistiques;
DROP TABLE IF EXISTS Performances;
DROP TABLE IF EXISTS Recommandations;

DROP TABLE IF EXISTS Passage;
DROP TABLE IF EXISTS Salle;

DROP TABLE IF EXISTS Commande_Client;
DROP TABLE IF EXISTS Article;
DROP TABLE IF EXISTS Categorie;

DROP TABLE IF EXISTS Commande_Fournisseur;
DROP TABLE IF EXISTS Fournisseur;

DROP TABLE IF EXISTS Contrat;
DROP TABLE IF EXISTS Coach;
DROP TABLE IF EXISTS Employe;
DROP TABLE IF EXISTS Poste;
DROP TABLE IF EXISTS Candidature;
DROP TABLE IF EXISTS RH;

DROP TABLE IF EXISTS Partenariat;
DROP TABLE IF EXISTS Marque;

DROP TABLE IF EXISTS Client;

SET FOREIGN_KEY_CHECKS = 1;

-- =========================
-- CLIENT
-- =========================
CREATE TABLE Client (
  id_client INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(50) NOT NULL,
  prenom VARCHAR(50) NOT NULL,
  email VARCHAR(120) UNIQUE,
  telephone VARCHAR(20),
  date_naissance DATE,
  date_inscription DATE DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;

-- =========================
-- FOURNISSEUR / COMMANDE_FOURNISSEUR
-- Concerner_4 : Fournisseur (0,n) --- (1,1) Commande_Fournisseur
-- Fournir : Fournisseur (0,n) --- (1,1) Article
-- =========================
CREATE TABLE Fournisseur (
  id_fournisseur INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(120) NOT NULL,
  email VARCHAR(120),
  telephone VARCHAR(20),
  adresse VARCHAR(150)
) ENGINE=InnoDB;

CREATE TABLE Commande_Fournisseur (
  id_cmd_fournisseur INT AUTO_INCREMENT PRIMARY KEY,
  date_commande DATE DEFAULT (CURRENT_DATE),
  statut ENUM('ENVOYEE','RECEPTIONNEE','ANNULEE') DEFAULT 'ENVOYEE',
  id_fournisseur INT NOT NULL,
  CONSTRAINT fk_cmdf_fourn FOREIGN KEY (id_fournisseur)
    REFERENCES Fournisseur(id_fournisseur)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Commander_2 : Commande_Fournisseur (1,1) --- (0,n) Article (avec attributs)
-- => table de lignes
CREATE TABLE Commander_2 (
  id_cmd_fournisseur INT NOT NULL,
  id_article INT NOT NULL,
  quantite INT NOT NULL,
  prix_achat DECIMAL(10,2),
  PRIMARY KEY (id_cmd_fournisseur, id_article),
  CONSTRAINT chk_cmdf_qte CHECK (quantite > 0)
) ENGINE=InnoDB;

-- =========================
-- CATEGORIE / ARTICLE
-- Appartenir : Article (1,1) --- (0,n) Categorie
-- Fournir : Article (1,1) --- (0,n) Fournisseur
-- =========================
CREATE TABLE Categorie (
  id_categorie INT AUTO_INCREMENT PRIMARY KEY,
  libelle VARCHAR(120) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Article (
  id_article INT AUTO_INCREMENT PRIMARY KEY,
  designation VARCHAR(120) NOT NULL,
  prix DECIMAL(10,2) NOT NULL,
  quantite_stock INT NOT NULL DEFAULT 0,
  id_categorie INT NOT NULL,
  id_fournisseur INT NOT NULL,
  CONSTRAINT fk_article_cat FOREIGN KEY (id_categorie)
    REFERENCES Categorie(id_categorie)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_article_fourn FOREIGN KEY (id_fournisseur)
    REFERENCES Fournisseur(id_fournisseur)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_article_prix CHECK (prix >= 0),
  CONSTRAINT chk_article_stock CHECK (quantite_stock >= 0)
) ENGINE=InnoDB;

-- FK sur Commander_2 (après Article)
ALTER TABLE Commander_2
  ADD CONSTRAINT fk_commander2_cmdf FOREIGN KEY (id_cmd_fournisseur)
    REFERENCES Commande_Fournisseur(id_cmd_fournisseur)
    ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_commander2_article FOREIGN KEY (id_article)
    REFERENCES Article(id_article)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- =========================
-- REDUCTION / Avoir_1 / ABONNEMENT
-- Avoir_1 : Reduction (0,n) --- (1,1) Article  -> (pratiquement, une réduction peut toucher plusieurs articles)
-- Octroyer : Reduction (0,n) --- (1,1) Abonnement (donc réduction obligatoire sur abonnement)
-- =========================
CREATE TABLE Reduction (
  id_reduction INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(30) UNIQUE,
  libelle VARCHAR(120),
  type_reduction ENUM('POURCENT','MONTANT') NOT NULL,
  valeur DECIMAL(10,2) NOT NULL,
  date_debut DATE,
  date_fin DATE,
  CONSTRAINT chk_reduc_val CHECK (valeur >= 0),
  CONSTRAINT chk_reduc_dates CHECK (date_fin IS NULL OR date_debut IS NULL OR date_fin >= date_debut)
) ENGINE=InnoDB;

-- Avoir_1 (N-N pratique) : Reduction <-> Article
CREATE TABLE Avoir_1 (
  id_reduction INT NOT NULL,
  id_article INT NOT NULL,
  PRIMARY KEY (id_reduction, id_article),
  CONSTRAINT fk_avoir1_red FOREIGN KEY (id_reduction)
    REFERENCES Reduction(id_reduction)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_avoir1_art FOREIGN KEY (id_article)
    REFERENCES Article(id_article)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Abonnement (
  id_abonnement INT AUTO_INCREMENT PRIMARY KEY,
  type_abonnement VARCHAR(60) NOT NULL,
  prix DECIMAL(10,2) NOT NULL,
  date_debut DATE NOT NULL,
  date_fin DATE,
  id_client INT NOT NULL,
  id_reduction INT NOT NULL,   -- Octroyer (1,1 côté Abonnement)
  CONSTRAINT fk_ab_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_ab_reduc FOREIGN KEY (id_reduction)
    REFERENCES Reduction(id_reduction)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_ab_prix CHECK (prix >= 0),
  CONSTRAINT chk_ab_dates CHECK (date_fin IS NULL OR date_fin >= date_debut)
) ENGINE=InnoDB;

-- =========================
-- COURS / PLANNINGS / RESERVER / PERMETTRE
-- Donner : Coach (0,n) --- (1,1) Cours
-- établir : Cours (1,1) --- (0,n) Plannings
-- Reserver : Client (0,n) --- (0,n) Plannings
-- Permettre : Abonnement (0,n) --- (0,n) Cours
-- =========================
CREATE TABLE Cours (
  id_cours INT AUTO_INCREMENT PRIMARY KEY,
  libelle VARCHAR(120) NOT NULL,
  capacite INT NOT NULL,
  description TEXT,
  id_coach INT NOT NULL,
  CONSTRAINT chk_cours_cap CHECK (capacite > 0)
) ENGINE=InnoDB;

CREATE TABLE Plannings (
  id_planning INT AUTO_INCREMENT PRIMARY KEY,
  date_cours DATE NOT NULL,
  heure_debut TIME NOT NULL,
  heure_fin TIME NOT NULL,
  id_cours INT NOT NULL,
  CONSTRAINT fk_plan_cours FOREIGN KEY (id_cours)
    REFERENCES Cours(id_cours)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_plan_heures CHECK (heure_fin > heure_debut)
) ENGINE=InnoDB;

CREATE TABLE Reserver (
  id_client INT NOT NULL,
  id_planning INT NOT NULL,
  date_reservation DATE DEFAULT (CURRENT_DATE),
  statut ENUM('CONFIRMEE','ANNULEE','EN_ATTENTE') DEFAULT 'CONFIRMEE',
  PRIMARY KEY (id_client, id_planning),
  CONSTRAINT fk_res_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_res_plan FOREIGN KEY (id_planning)
    REFERENCES Plannings(id_planning)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Permettre (
  id_abonnement INT NOT NULL,
  id_cours INT NOT NULL,
  PRIMARY KEY (id_abonnement, id_cours),
  CONSTRAINT fk_perm_ab FOREIGN KEY (id_abonnement)
    REFERENCES Abonnement(id_abonnement)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_perm_cours FOREIGN KEY (id_cours)
    REFERENCES Cours(id_cours)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================
-- COMMANDE_CLIENT / CONSTITUER / PAIEMENT / LIVRAISON
-- Passer : Client (0,n) --- (1,1) Commande_Client
-- Constituer : Commande_Client (0,n) --- (0,n) Article (avec quantite)
-- Correspondre : Commande_Client (1,1) --- (1,n) Paiement
-- Livrer : Commande_Client (1,1) --- (1,n) Livraison
-- =========================
CREATE TABLE Commande_Client (
  id_commande INT AUTO_INCREMENT PRIMARY KEY,
  date_commande DATE DEFAULT (CURRENT_DATE),
  statut ENUM('EN_COURS','PAYEE','EXPEDIEE','LIVREE','ANNULEE') DEFAULT 'EN_COURS',
  id_client INT NOT NULL,
  CONSTRAINT fk_cmd_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Constituer (
  id_commande INT NOT NULL,
  id_article INT NOT NULL,
  quantite INT NOT NULL,
  prix_unitaire DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (id_commande, id_article),
  CONSTRAINT fk_const_cmd FOREIGN KEY (id_commande)
    REFERENCES Commande_Client(id_commande)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_const_art FOREIGN KEY (id_article)
    REFERENCES Article(id_article)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_const_qte CHECK (quantite > 0),
  CONSTRAINT chk_const_pu CHECK (prix_unitaire >= 0)
) ENGINE=InnoDB;

CREATE TABLE Paiement (
  id_paiement INT AUTO_INCREMENT PRIMARY KEY,
  date_paiement DATE DEFAULT (CURRENT_DATE),
  mode ENUM('CB','VIREMENT','ESPECES','PAYPAL','AUTRE') NOT NULL,
  montant DECIMAL(10,2) NOT NULL,
  statut ENUM('ACCEPTE','REFUSE','EN_ATTENTE') DEFAULT 'EN_ATTENTE',
  id_commande INT NOT NULL,
  CONSTRAINT fk_pay_cmd FOREIGN KEY (id_commande)
    REFERENCES Commande_Client(id_commande)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_pay_montant CHECK (montant >= 0)
) ENGINE=InnoDB;

CREATE TABLE Livraison (
  id_livraison INT AUTO_INCREMENT PRIMARY KEY,
  adresse VARCHAR(150) NOT NULL,
  code_postal VARCHAR(10) NOT NULL,
  ville VARCHAR(100) NOT NULL,
  pays VARCHAR(80) DEFAULT 'France',
  date_expedition DATE,
  date_livraison DATE,
  statut ENUM('PREPARATION','EXPEDIEE','LIVREE','RETOUR') DEFAULT 'PREPARATION',
  id_commande INT NOT NULL,
  CONSTRAINT fk_liv_cmd FOREIGN KEY (id_commande)
    REFERENCES Commande_Client(id_commande)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_liv_dates CHECK (date_livraison IS NULL OR date_expedition IS NULL OR date_livraison >= date_expedition)
) ENGINE=InnoDB;

-- =========================
-- AVIS (Concerner + Rédiger)
-- Concerner : Article (0,n) --- (1,1) Avis
-- Rédiger : Client (0,n) --- (1,1) Avis
-- =========================
CREATE TABLE Avis (
  id_avis INT AUTO_INCREMENT PRIMARY KEY,
  note TINYINT NOT NULL,
  texte TEXT,
  date_avis DATE DEFAULT (CURRENT_DATE),
  id_client INT NOT NULL,
  id_article INT NOT NULL,
  CONSTRAINT fk_avis_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_avis_article FOREIGN KEY (id_article)
    REFERENCES Article(id_article)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_avis_note CHECK (note BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- =========================
-- SALLE / PASSAGE / COMMENTAIRE
-- Passer82 : Client (0,n) --- (1,1) Passage
-- Concerner_2 : Passage (1,1) --- (0,n) Salle  (=> chaque passage concerne 1 salle)
-- Rédiger_2 : Client (0,n) --- (1,1) Commentaire
-- Concerner_3 : Commentaire (1,1) --- (0,n) Salle (=> commentaire concerne 1 salle)
-- =========================
CREATE TABLE Salle (
  id_salle INT AUTO_INCREMENT PRIMARY KEY,
  nom_salle VARCHAR(120) NOT NULL UNIQUE,
  capacite INT NOT NULL,
  CONSTRAINT chk_salle_cap CHECK (capacite > 0)
) ENGINE=InnoDB;

CREATE TABLE Passage (
  id_passage INT AUTO_INCREMENT PRIMARY KEY,
  date_passage DATETIME DEFAULT CURRENT_TIMESTAMP,
  id_client INT NOT NULL,
  id_salle INT NOT NULL,
  CONSTRAINT fk_pass_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pass_salle FOREIGN KEY (id_salle)
    REFERENCES Salle(id_salle)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Commentaire (
  id_commentaire INT AUTO_INCREMENT PRIMARY KEY,
  texte TEXT NOT NULL,
  date_commentaire DATETIME DEFAULT CURRENT_TIMESTAMP,
  id_client INT NOT NULL,
  id_salle INT NOT NULL,
  CONSTRAINT fk_com_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_com_salle FOREIGN KEY (id_salle)
    REFERENCES Salle(id_salle)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================
-- PROGRAMME / ACCEDER / RECO / STATS / PERF
-- Accéder : Client (0,n) --- (0,n) Programme (N-N)
-- (Le MCD a aussi Avoir_3, Avoir_4, Avoir_5 autour Reco/Stats/Perf :
--  je modélise proprement en tables avec FK vers Client (+ Programme optionnel))
-- =========================
CREATE TABLE Programme (
  id_programme INT AUTO_INCREMENT PRIMARY KEY,
  titre VARCHAR(120) NOT NULL,
  description TEXT,
  date_creation DATE DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;

CREATE TABLE Acceder (
  id_client INT NOT NULL,
  id_programme INT NOT NULL,
  date_acces DATE DEFAULT (CURRENT_DATE),
  PRIMARY KEY (id_client, id_programme),
  CONSTRAINT fk_acc_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_acc_prog FOREIGN KEY (id_programme)
    REFERENCES Programme(id_programme)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Recommandations (
  id_reco INT AUTO_INCREMENT PRIMARY KEY,
  date_reco DATE DEFAULT (CURRENT_DATE),
  contenu TEXT NOT NULL,
  id_client INT NOT NULL,
  id_programme INT NULL,
  CONSTRAINT fk_reco_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_reco_prog FOREIGN KEY (id_programme)
    REFERENCES Programme(id_programme)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Statistiques (
  id_stat INT AUTO_INCREMENT PRIMARY KEY,
  date_stat DATE DEFAULT (CURRENT_DATE),
  poids DECIMAL(6,2),
  imc DECIMAL(5,2),
  masse_grasse DECIMAL(5,2),
  id_client INT NOT NULL,
  id_programme INT NULL,
  CONSTRAINT fk_stat_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_stat_prog FOREIGN KEY (id_programme)
    REFERENCES Programme(id_programme)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Performances (
  id_perf INT AUTO_INCREMENT PRIMARY KEY,
  date_perf DATE DEFAULT (CURRENT_DATE),
  exercice VARCHAR(120),
  valeur DECIMAL(10,2),
  unite VARCHAR(20),
  id_client INT NOT NULL,
  id_programme INT NULL,
  CONSTRAINT fk_perf_client FOREIGN KEY (id_client)
    REFERENCES Client(id_client)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_perf_prog FOREIGN KEY (id_programme)
    REFERENCES Programme(id_programme)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================
-- RH / POSTE / EMPLOYE / COACH / CONTRAT / CANDIDATURE / PARTENARIAT / MARQUE
-- Fixer_horaire : Poste (1,1) --- (0,n) RH  -> FK dans Poste
-- Occuper : Poste (1,1) --- (0,n) Employe  -> FK dans Employe (et donc Employe peut avoir plusieurs postes dans le temps)
-- Posséder : Contrat (0,n) --- (1,1) Employe -> FK id_employe dans Contrat
-- Valider_2 : Contrat (1,1) --- (0,n) RH -> FK id_rh dans Contrat
-- Effectuer : Coach (0,n) --- (1,1) Candidature -> FK id_coach dans Candidature
-- Valider : Candidature (1,1) --- (0,n) RH -> FK id_rh dans Candidature
-- Gérer : Partenariat (1,1) --- (0,n) RH -> FK id_rh dans Partenariat
-- Collaborer : Partenariat (0,n) --- (0,n) Marque -> table N-N
-- =========================
CREATE TABLE RH (
  id_rh INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(50) NOT NULL,
  prenom VARCHAR(50) NOT NULL,
  email VARCHAR(120) UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Poste (
  id_poste INT AUTO_INCREMENT PRIMARY KEY,
  libelle VARCHAR(100) NOT NULL UNIQUE,
  salaire DECIMAL(10,2),
  id_rh INT NOT NULL, -- fixer_horaire (1,1 côté Poste)
  CONSTRAINT fk_poste_rh FOREIGN KEY (id_rh)
    REFERENCES RH(id_rh)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_poste_salaire CHECK (salaire IS NULL OR salaire >= 0)
) ENGINE=InnoDB;

CREATE TABLE Employe (
  id_employe INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(50) NOT NULL,
  prenom VARCHAR(50) NOT NULL,
  email VARCHAR(120) UNIQUE,
  date_embauche DATE,
  id_poste INT NOT NULL, -- occuper (1,1 côté Poste dans ton MCD => je force NOT NULL)
  CONSTRAINT fk_emp_poste FOREIGN KEY (id_poste)
    REFERENCES Poste(id_poste)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Coach (
  id_coach INT PRIMARY KEY,  -- spécialisation d’employé
  CONSTRAINT fk_coach_emp FOREIGN KEY (id_coach)
    REFERENCES Employe(id_employe)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- FK Coach dans Cours (Donner)
ALTER TABLE Cours
  ADD CONSTRAINT fk_cours_coach FOREIGN KEY (id_coach)
    REFERENCES Coach(id_coach)
    ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE TABLE Contrat (
  id_contrat INT AUTO_INCREMENT PRIMARY KEY,
  type_contrat VARCHAR(50) NOT NULL,
  date_debut DATE NOT NULL,
  date_fin DATE,
  id_employe INT NOT NULL, -- posséder
  id_rh INT NOT NULL,      -- valider_2 (1,1 côté Contrat)
  CONSTRAINT fk_contrat_emp FOREIGN KEY (id_employe)
    REFERENCES Employe(id_employe)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_contrat_rh FOREIGN KEY (id_rh)
    REFERENCES RH(id_rh)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_contrat_dates CHECK (date_fin IS NULL OR date_fin >= date_debut)
) ENGINE=InnoDB;

CREATE TABLE Candidature (
  id_candidature INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(50) NOT NULL,
  prenom VARCHAR(50) NOT NULL,
  email VARCHAR(120),
  date_candidature DATE DEFAULT (CURRENT_DATE),
  statut ENUM('EN_ATTENTE','VALIDEE','REFUSEE') DEFAULT 'EN_ATTENTE',
  id_rh INT NOT NULL,     -- valider (1,1 côté Candidature)
  id_coach INT NOT NULL,  -- effectuer (1,1 côté Candidature)
  CONSTRAINT fk_cand_rh FOREIGN KEY (id_rh)
    REFERENCES RH(id_rh)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cand_coach FOREIGN KEY (id_coach)
    REFERENCES Coach(id_coach)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Partenariat (
  id_partenariat INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(150) NOT NULL,
  type_partenariat VARCHAR(80),
  date_debut DATE,
  date_fin DATE,
  id_rh INT NOT NULL, -- gérer (1,1 côté Partenariat)
  CONSTRAINT fk_part_rh FOREIGN KEY (id_rh)
    REFERENCES RH(id_rh)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_part_dates CHECK (date_fin IS NULL OR date_debut IS NULL OR date_fin >= date_debut)
) ENGINE=InnoDB;

CREATE TABLE Marque (
  id_marque INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(120) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Collaborer (
  id_partenariat INT NOT NULL,
  id_marque INT NOT NULL,
  PRIMARY KEY (id_partenariat, id_marque),
  CONSTRAINT fk_collab_part FOREIGN KEY (id_partenariat)
    REFERENCES Partenariat(id_partenariat)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_collab_marque FOREIGN KEY (id_marque)
    REFERENCES Marque(id_marque)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================
-- INDEX utiles
-- =========================
CREATE INDEX idx_article_cat ON Article(id_categorie);
CREATE INDEX idx_article_fourn ON Article(id_fournisseur);
CREATE INDEX idx_cmd_client ON Commande_Client(id_client);
CREATE INDEX idx_passage_client ON Passage(id_client);
CREATE INDEX idx_planning_date ON Plannings(date_cours);
