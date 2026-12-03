-- Selected statements from the completed academic permissions script, May 2026.
-- Requires the authorized original schema and previously created principals.
-- Isolated lab only; not a standalone deployment script. No credentials.
USE BoutiqueXcel;
GO
ALTER ROLE db_owner ADD MEMBER [BOUTIQUE\GRP-DBA];
GO
GRANT SELECT ON SCHEMA::Catalogue TO [BOUTIQUE\GRP-Gestionnaires];
GRANT INSERT, UPDATE, DELETE ON Catalogue.Produits TO [BOUTIQUE\GRP-Gestionnaires];
GRANT INSERT, UPDATE, DELETE ON Catalogue.Categories TO [BOUTIQUE\GRP-Gestionnaires];
GRANT EXECUTE ON Catalogue.uspMAJStock TO [BOUTIQUE\GRP-Gestionnaires];
GRANT SELECT ON Ventes.vueCommandesDetail TO [BOUTIQUE\GRP-Gestionnaires];
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::RH TO [BOUTIQUE\GRP-Gestionnaires];
GO
GRANT SELECT ON Catalogue.vueCataloguePublic TO [BOUTIQUE\GRP-Vendeurs];
GRANT SELECT ON Ventes.vueCommandesDetail TO [BOUTIQUE\GRP-Vendeurs];
GRANT EXECUTE ON Ventes.uspNouvelleCommande TO [BOUTIQUE\GRP-Vendeurs];
DENY SELECT ON Catalogue.Produits TO [BOUTIQUE\GRP-Vendeurs];
DENY SELECT ON Catalogue.Categories TO [BOUTIQUE\GRP-Vendeurs];
DENY SELECT, INSERT, UPDATE, DELETE ON Ventes.Commandes TO [BOUTIQUE\GRP-Vendeurs];
DENY SELECT, INSERT, UPDATE, DELETE ON Ventes.LignesCommande TO [BOUTIQUE\GRP-Vendeurs];
DENY SELECT, INSERT, UPDATE, DELETE ON Ventes.Clients TO [BOUTIQUE\GRP-Vendeurs];
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::RH TO [BOUTIQUE\GRP-Vendeurs];
GO
GRANT SELECT, INSERT, UPDATE ON SCHEMA::RH TO [BOUTIQUE\GRP-RH];
GRANT EXECUTE ON RH.fnCalculPrime TO [BOUTIQUE\GRP-RH];
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Catalogue TO [BOUTIQUE\GRP-RH];
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Ventes TO [BOUTIQUE\GRP-RH];
GO
GRANT SELECT ON Catalogue.vueCataloguePublic TO app_boutique;
GRANT SELECT ON Ventes.vueCommandesDetail TO app_boutique;
DENY SELECT ON Catalogue.Produits TO app_boutique;
DENY SELECT ON Catalogue.Categories TO app_boutique;
DENY SELECT ON Ventes.Commandes TO app_boutique;
DENY SELECT ON Ventes.LignesCommande TO app_boutique;
DENY SELECT ON Ventes.Clients TO app_boutique;
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::RH TO app_boutique;
GO
