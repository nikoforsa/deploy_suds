-- Database: stf_database
create user uvtsadmin
with
    password 'VTSAdmin';

-- DROP DATABASE IF EXISTS stf_database;

-- CREATE DATABASE stf_database
-- WITH
--     OWNER = u_vtsadmin ENCODING = 'UTF8' LC_COLLATE = 'ru_RU.UTF-8' LC_CTYPE = 'ru_RU.UTF-8' TABLESPACE = pg_default CONNECTION
-- LIMIT
--     = -1 IS_TEMPLATE = False;

GRANT all privileges 
ON 
    DATABASE stf_database 
TO uvtsadmin;
ALTER USER uvtsadmin WITH SUPERUSER;

CREATE ROLE admin;

--  \c[onnect] {[DBNAME|- USER|- HOST|- PORT|-] | conninfo}
--                          connect to new database (currently "postgres")
-- \c stf_database uvtsadmin;
