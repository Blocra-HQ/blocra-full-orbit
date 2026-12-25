-- BlocRA connects with a read-only role. Run as the database owner.
GRANT CONNECT ON DATABASE demo_merchant TO blocra_reader;
GRANT USAGE ON SCHEMA public TO blocra_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO blocra_reader;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO blocra_reader;
