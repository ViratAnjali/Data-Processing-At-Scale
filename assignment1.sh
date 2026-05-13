#!/bin/bash

# Variables for database connection
DB_HOST="localhost"
DB_NAME="postgres"
DB_USER="postgres"
DB_PASSWORD="postgres"

# Export password to avoid password prompt
export PGPASSWORD="$DB_PASSWORD"

# Step 1: Execute create_tables.sql
psql -h "$DB_HOST" -U "$DB_USER" -d "$DB_NAME" -f create_tables.sql

# Step 2: Execute create_relations.sql
psql -h "$DB_HOST" -U "$DB_USER" -d "$DB_NAME" -f create_relations.sql

# Step 3: Use pg_bulkload to insert data into tables (replace file paths as needed)
pg_bulkload -i authors.csv -O authors -d "$DB_NAME" -U "$DB_USER" -h "$DB_HOST" --option SKIP=1
pg_bulkload -i subreddits.csv -O subreddits -d "$DB_NAME" -U "$DB_USER" -h "$DB_HOST" --option SKIP=1
pg_bulkload -i submissions.csv -O submissions -d "$DB_NAME" -U "$DB_USER" -h "$DB_HOST" --option SKIP=1
pg_bulkload -i comments.csv -O comments -d "$DB_NAME" -U "$DB_USER" -h "$DB_HOST" --option SKIP=1

# Step 4: Execute queries.sql
psql -h "$DB_HOST" -U "$DB_USER" -d "$DB_NAME" -f queries.sql

# Unset the password variable
unset PGPASSWORD

echo "All SQL scripts and bulk load completed."
