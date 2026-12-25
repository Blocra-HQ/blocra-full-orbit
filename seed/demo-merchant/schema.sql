-- DEMO Merchant schema (testnet demo store for BlocRA). Safe to re-run.
CREATE TABLE IF NOT EXISTS products (
    id          TEXT PRIMARY KEY,
    name        TEXT NOT NULL,
    price       NUMERIC(20,7) NOT NULL,      -- in testnet USDC
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS customers (
    id          SERIAL PRIMARY KEY,
    name        TEXT NOT NULL,
    account     TEXT NOT NULL UNIQUE,        -- Stellar testnet G... address
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- status: created (invoice issued) | paid (settled on Stellar) | failed (payment failed on-chain)
CREATE TABLE IF NOT EXISTS orders (
    id          INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    product_id  TEXT NOT NULL REFERENCES products(id),
    amount      NUMERIC(20,7) NOT NULL,
    asset       TEXT NOT NULL,               -- USDC:GBBD47IF... (Circle testnet USDC)
    memo        TEXT NOT NULL,               -- the order id, put in the payment memo
    status      TEXT NOT NULL DEFAULT 'created',
    tx_hash     TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    paid_at     TIMESTAMPTZ,
    note        TEXT                         -- which demo case this order is
);

INSERT INTO products (id, name, price) VALUES
  ('mug',    'BlocRA mug (demo)',     12.0000000),
  ('tee',    'Ledger tee (demo)',     25.0000000),
  ('sticker','Sticker pack (demo)',    3.5000000)
ON CONFLICT (id) DO NOTHING;
