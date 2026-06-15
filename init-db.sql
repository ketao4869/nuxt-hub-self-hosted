-- Initialize NuxtHub database schema
-- This script creates the necessary tables for NuxtHub

CREATE SCHEMA IF NOT EXISTS nuxthub;
GRANT ALL PRIVILEGES ON SCHEMA nuxthub TO nuxthub_user;

-- Enable useful extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Note: NuxtHub will auto-create tables based on your schema definitions
-- in server/db/schema.ts during the first run

COMMIT;
