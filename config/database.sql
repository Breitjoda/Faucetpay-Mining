-- Faucetpay Mining Database Schema

-- ============================================
-- USERS TABLE
-- ============================================
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    wallet_address VARCHAR(42) NOT NULL,
    api_key VARCHAR(255) UNIQUE,
    status VARCHAR(50) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP
);

-- ============================================
-- MINING_SESSIONS TABLE
-- ============================================
CREATE TABLE mining_sessions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    session_token VARCHAR(255) UNIQUE NOT NULL,
    status VARCHAR(50) DEFAULT 'active',
    start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    end_time TIMESTAMP,
    hashrate_avg DECIMAL(15, 2),
    total_shares INT DEFAULT 0,
    accepted_shares INT DEFAULT 0,
    rejected_shares INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- MINING_STATS TABLE
-- ============================================
CREATE TABLE mining_stats (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    session_id INTEGER REFERENCES mining_sessions(id) ON DELETE SET NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    hashrate DECIMAL(15, 2),
    power_consumption DECIMAL(10, 2),
    temperature DECIMAL(5, 2),
    gpu_id VARCHAR(50),
    shares_found INT,
    difficulty DECIMAL(15, 2)
);

-- ============================================
-- REWARDS TABLE
-- ============================================
CREATE TABLE rewards (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    amount DECIMAL(20, 8) NOT NULL,
    currency VARCHAR(10) DEFAULT 'ETH',
    transaction_hash VARCHAR(66),
    status VARCHAR(50) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    paid_at TIMESTAMP
);

-- ============================================
-- TRANSACTIONS TABLE
-- ============================================
CREATE TABLE transactions (
    id SERIAL PRIMARY KEY,
    from_user_id INTEGER REFERENCES users(id),
    to_address VARCHAR(42) NOT NULL,
    amount DECIMAL(20, 8) NOT NULL,
    transaction_hash VARCHAR(66),
    gas_fee DECIMAL(20, 8),
    status VARCHAR(50) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    confirmed_at TIMESTAMP
);

-- ============================================
-- POOLS TABLE
-- ============================================
CREATE TABLE pools (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    url VARCHAR(255) NOT NULL,
    port INT,
    difficulty DECIMAL(15, 2),
    min_payout DECIMAL(20, 8),
    fee_percentage DECIMAL(5, 2),
    status VARCHAR(50) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- WALLET_ADDRESSES TABLE
-- ============================================
CREATE TABLE wallet_addresses (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    address VARCHAR(42) NOT NULL,
    chain VARCHAR(50) DEFAULT 'ethereum',
    is_primary BOOLEAN DEFAULT false,
    balance DECIMAL(20, 8) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, address)
);

-- ============================================
-- SYSTEM_CONFIG TABLE
-- ============================================
CREATE TABLE system_config (
    id SERIAL PRIMARY KEY,
    config_key VARCHAR(255) UNIQUE NOT NULL,
    config_value TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- INDEXES
-- ============================================
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_wallet ON users(wallet_address);
CREATE INDEX idx_mining_sessions_user ON mining_sessions(user_id);
CREATE INDEX idx_mining_stats_user ON mining_stats(user_id);
CREATE INDEX idx_mining_stats_timestamp ON mining_stats(timestamp);
CREATE INDEX idx_rewards_user ON rewards(user_id);
CREATE INDEX idx_transactions_user ON transactions(from_user_id);
CREATE INDEX idx_wallet_user ON wallet_addresses(user_id);

-- ============================================
-- INITIAL DATA
-- ============================================
INSERT INTO system_config (config_key, config_value) VALUES
    ('min_payout_threshold', '0.01'),
    ('fee_percentage', '2.5'),
    ('pool_timeout', '300'),
    ('api_version', '1.0.0');
