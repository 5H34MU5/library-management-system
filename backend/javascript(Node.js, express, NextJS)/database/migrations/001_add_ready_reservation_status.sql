-- Apply once to an existing library_management database.
-- Fresh databases should use the updated database/schema.sql.
ALTER TABLE reservations
MODIFY COLUMN status ENUM('waiting', 'ready', 'fulfilled', 'cancelled', 'expired')
NOT NULL DEFAULT 'waiting';
