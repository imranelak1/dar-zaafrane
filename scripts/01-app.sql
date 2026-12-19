-- Le rôle de l'application peut créer ses tables sans administrer le serveur.
\getenv app_password APP_DB_PASSWORD
CREATE ROLE dar_zaafrane LOGIN PASSWORD :'app_password';
GRANT CONNECT ON DATABASE dar_zaafrane TO dar_zaafrane;
GRANT USAGE, CREATE ON SCHEMA public TO dar_zaafrane;
