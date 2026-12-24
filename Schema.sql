CREATE DATABASE IF NOT EXISTS wallet_db;-- base de donnee principale
USE wallet_db;

CREATE TABLE IF NOT EXISTS users-- table des utilisateurs
(
    id              INT PRIMARY KEY AUTO_INCREMENT,-- identifiant de l'utilisateur
    full_name       VARCHAR(100) NOT NULL,-- Nom complet
    username        VARCHAR(50) NOT NULL UNIQUE,-- Nom de connexion
    password_hash   VARCHAR(255) NOT NULL,-- Empreint du mot de passe
    role            ENUM("CLIENT","MARCHANT","ADMIN") NOT NULL DEFAULT "CLIENT",
    status          ENUM("ACTIF","SUSPENDU") NOT NULL-- date d'inscription
);

CREATE TABLE IF NOT EXISTS  wallets-- table des portefeuilles
(
    id              INT PRIMARY KEY AUTO_INCREMENT,-- identifiant du portefeuille
    user_id         INT NOT NULL,-- proprietaire du portefeuille
    currency_code   CHAR(3) NOT NULL,-- XAF,USD,ou EUR(Monnaie)
    balance         DECIMAL(19,2) NOT NULL  DEFAULT 0.00 CHECK (balance >= 0),-- Solde du portefeuille
    UNIQUE(user_id,currency_code),-- un utilisateur a le droit d'avoir une seul poche de devise
    FOREIGN KEY (user_id) REFERENCES users(id)-- cle etrangere
);

CREATE TABLE IF NOT EXISTS exchange_rates-- table des taux de change
(
    id              INT PRIMARY KEY,-- Identifiant du taux
    from_currency   CHAR(3) NOT NULL,-- Devise etrange(USD,EUR)
    to_currency     CHAR(3) NOT NULL DEFAULT "XAF",-- Devise de base
    rate            DECIMAL(19,10) NOT NULL CHECK(rate > 0),-- XAF pour 1 unite de la devise etrangere
    effective_at    DATETIME NOT NULL,-- Date d'entree en vigueur
    updated_by      INT,-- Administrateur qui a saisi le taux
    FOREIGN KEY (updated_by) REFERENCES users(id)-- cle etrangere
);

CREATE TABLE IF NOT EXISTS app_config-- Table des parametres de l'application
(
    param_key       VARCHAR(50) PRIMARY KEY,-- Nom du parametre
    param_value     DECIMAL(19,10) NOT NULL-- Valeur du parametre
);

CREATE TABLE  IF NOT EXISTS transactions-- Table des tansactions
(
    id                 INT PRIMARY KEY,-- Identifiant interne
    transaction_ref    VARCHAR(40) NOT NULL UNIQUE,-- Reference visible sur le recu(Empeche les doublons)
    transaction_type   ENUM("TRANSFERT","PAIEMENT_MARCHAND") NOT NULL,
    sender_user_id     INT NOT NULL,-- Expediteur
    receiver_user_id   INT NOT NULL,-- Destinataire
    source_amount      DECIMAL(19,2) NOT NULL,-- montant envoye
    source_currency    CHAR(3) NOT NULL,-- Divise du montant envoye
    target_amount      DECIMAL(19,2) NOT NULL,-- Montant converti
    target_concurrency CHAR(3) NOT NULL,-- Devise du montant converti
    exchange_rate_used DECIMAL(19,10) NOT NULL,-- Taux fige au moment de l'operation
    percentage_fee     DECIMAL(19,2) NOT NULL,-- Frais en pourcentage
    fixed_fee          DECIMAL(19,2) NOT NULL,-- frais fixes
    total_fee          DECIMAL(19,2) NOT NULL,-- Frais de transaction totaux
    tax_rate           DECIMAL(7,4) NOT NULL,-- Taux de taxe applique
    tax_amount         DECIMAL(19,2) NOT NULL,-- montant de la taxe
    commission_rate    DECIMAL(7,4) NULL,-- Taux de commission(Paiements marchands)
    commission_amount  DECIMAL(19,2) NULL,-- Taux de retenue au commercant
    sender_debit       DECIMAL(19,2) NOT NULL,-- Montant retire al'expediteur
    receiver_credit    DECIMAL(19,2) NOT NULL,-- Montant recu par le Destinataire
    status             ENUM("REUSSIE","REFUSEE") NOT NULL,
    created_at         DATETIME NOT NULL,-- Date et heure de l'operation
    FOREIGN KEY(sender_user_id) REFERENCES users(id),
    FOREIGN KEY(receiver_user_id) REFERENCES users(id)
);

-- insertion des parametres de base(FR-04, FR-05, FR-08)
INSERT INTO app_config VALUES(
    "fee_percent", 0.0250000000
),(
    "fixed_fee_xaf", 100.000000000
),(
    "tax_rate", 0.1925000000
),(
    "merchant_commission", 0.010000000
);
