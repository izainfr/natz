PRAGMA foreign_keys = ON;
CREATE TABLE IF NOT EXISTS users (
 id TEXT PRIMARY KEY, username TEXT NOT NULL UNIQUE, display_name TEXT NOT NULL,
 password_hash TEXT NOT NULL, role TEXT NOT NULL CHECK(role IN ('owner','manager','receptionist','technician','accountant')),
 active INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS sessions (
 token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 expires_at TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS customers (
 id TEXT PRIMARY KEY, name TEXT NOT NULL, phone TEXT NOT NULL, email TEXT, address TEXT,
 notes TEXT, created_by TEXT REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_customers_phone ON customers(phone);
CREATE INDEX IF NOT EXISTS idx_customers_name ON customers(name);
CREATE TABLE IF NOT EXISTS jobs (
 id TEXT PRIMARY KEY, ticket_no INTEGER NOT NULL UNIQUE,
 customer_id TEXT NOT NULL REFERENCES customers(id), brand TEXT NOT NULL, model TEXT, serial_number TEXT,
 service_category TEXT NOT NULL, complaint TEXT NOT NULL, physical_condition TEXT, accessories TEXT,
 status TEXT NOT NULL DEFAULT 'Received', priority TEXT NOT NULL DEFAULT 'Normal',
 quotation REAL NOT NULL DEFAULT 0, parts_cost REAL NOT NULL DEFAULT 0, labour_cost REAL NOT NULL DEFAULT 0,
 technician_id TEXT REFERENCES users(id), created_by TEXT REFERENCES users(id),
 received_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, promised_at TEXT, ready_at TEXT, delivered_at TEXT,
 updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, manager_note TEXT
);
CREATE INDEX IF NOT EXISTS idx_jobs_status ON jobs(status);
CREATE INDEX IF NOT EXISTS idx_jobs_received ON jobs(received_at);
CREATE INDEX IF NOT EXISTS idx_jobs_customer ON jobs(customer_id);
CREATE TABLE IF NOT EXISTS job_status_history (
 id TEXT PRIMARY KEY, job_id TEXT NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
 old_status TEXT, new_status TEXT NOT NULL, changed_by TEXT REFERENCES users(id), note TEXT,
 changed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS payments (
 id TEXT PRIMARY KEY, job_id TEXT NOT NULL REFERENCES jobs(id), amount REAL NOT NULL CHECK(amount>0),
 method TEXT NOT NULL, reference TEXT, idempotency_key TEXT NOT NULL UNIQUE,
 received_by TEXT REFERENCES users(id), reversed_at TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_payments_job ON payments(job_id);
CREATE TABLE IF NOT EXISTS expenses (
 id TEXT PRIMARY KEY, description TEXT NOT NULL, category TEXT NOT NULL, amount REAL NOT NULL CHECK(amount>0),
 payment_method TEXT NOT NULL, reference TEXT, created_by TEXT REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS parts (
 id TEXT PRIMARY KEY, sku TEXT UNIQUE, name TEXT NOT NULL, quantity INTEGER NOT NULL DEFAULT 0 CHECK(quantity>=0),
 reorder_level INTEGER NOT NULL DEFAULT 0, unit_cost REAL NOT NULL DEFAULT 0, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS stock_movements (
 id TEXT PRIMARY KEY, part_id TEXT NOT NULL REFERENCES parts(id), job_id TEXT REFERENCES jobs(id),
 movement_type TEXT NOT NULL, quantity INTEGER NOT NULL, unit_cost REAL NOT NULL DEFAULT 0,
 note TEXT, created_by TEXT REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS job_parts (
 id TEXT PRIMARY KEY, job_id TEXT NOT NULL REFERENCES jobs(id), part_id TEXT NOT NULL REFERENCES parts(id),
 quantity INTEGER NOT NULL CHECK(quantity>0), unit_cost REAL NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS notification_log (
 id TEXT PRIMARY KEY, job_id TEXT NOT NULL REFERENCES jobs(id), channel TEXT NOT NULL DEFAULT 'whatsapp',
 template_key TEXT NOT NULL, phone TEXT NOT NULL, message TEXT NOT NULL,
 initiated_by TEXT REFERENCES users(id), initiated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS audit_logs (
 id TEXT PRIMARY KEY, user_id TEXT REFERENCES users(id), action TEXT NOT NULL,
 entity_type TEXT NOT NULL, entity_id TEXT, details TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS settings (
 key TEXT PRIMARY KEY, value TEXT NOT NULL, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT OR IGNORE INTO settings(key,value) VALUES ('shop_name','ATZ ELECTRONICS'),('currency','PKR'),('uncollected_policy','custom_pending');
CREATE TABLE IF NOT EXISTS counters (name TEXT PRIMARY KEY, next_value INTEGER NOT NULL);
INSERT OR IGNORE INTO counters(name,next_value) VALUES ('ticket',1);
CREATE TABLE IF NOT EXISTS login_attempts (
 ip_hash TEXT PRIMARY KEY, attempts INTEGER NOT NULL DEFAULT 0,
 window_started TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
