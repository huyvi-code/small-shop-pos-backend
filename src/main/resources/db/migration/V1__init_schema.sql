-- ============================================================================
-- Small Shop POS & Inventory System - Initial Schema (PostgreSQL 16)
-- Aligns with Bài kiểm tra số 1 & số 2:
--   * ACID integrity & Defense-in-depth constraint: CHECK (stock_qty >= 0)
--   * Immutable inventory ledger (inventory_transactions) & audit_logs
--   * Optimized B-Tree indexes for 5,000+ products & 100,000+ orders/year
-- ============================================================================

CREATE TABLE users (
    id              BIGSERIAL PRIMARY KEY,
    username        VARCHAR(50)  NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    full_name       VARCHAR(120) NOT NULL,
    role            VARCHAR(20)  NOT NULL CHECK (role IN ('OWNER', 'CASHIER', 'WAREHOUSE')),
    active          BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE categories (
    id              BIGSERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL UNIQUE,
    description     TEXT,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE products (
    id                   BIGSERIAL PRIMARY KEY,
    sku                  VARCHAR(50)    NOT NULL UNIQUE,
    barcode              VARCHAR(64)    UNIQUE,
    name                 VARCHAR(200)   NOT NULL,
    category_id          BIGINT         REFERENCES categories(id) ON DELETE SET NULL,
    unit                 VARCHAR(30)    NOT NULL DEFAULT 'Cái',
    cost_price           NUMERIC(14, 2) NOT NULL DEFAULT 0 CHECK (cost_price >= 0),
    sale_price           NUMERIC(14, 2) NOT NULL CHECK (sale_price >= 0),
    stock_qty            INTEGER        NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    min_stock_threshold  INTEGER        NOT NULL DEFAULT 5 CHECK (min_stock_threshold >= 0),
    active               BOOLEAN        NOT NULL DEFAULT TRUE,
    created_at           TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_products_barcode  ON products (barcode) WHERE barcode IS NOT NULL;
CREATE INDEX idx_products_name     ON products (name);
CREATE INDEX idx_products_category ON products (category_id);

CREATE TABLE customers (
    id              BIGSERIAL PRIMARY KEY,
    full_name       VARCHAR(120) NOT NULL,
    phone           VARCHAR(20)  UNIQUE,
    email           VARCHAR(120),
    address         TEXT,
    notes           TEXT,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_customers_phone ON customers (phone) WHERE phone IS NOT NULL;

CREATE TABLE orders (
    id              BIGSERIAL PRIMARY KEY,
    order_code      VARCHAR(40)    NOT NULL UNIQUE,
    cashier_id      BIGINT         NOT NULL REFERENCES users(id),
    customer_id     BIGINT         REFERENCES customers(id) ON DELETE SET NULL,
    subtotal        NUMERIC(14, 2) NOT NULL CHECK (subtotal >= 0),
    discount_amount NUMERIC(14, 2) NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
    total_amount    NUMERIC(14, 2) NOT NULL CHECK (total_amount >= 0),
    paid_amount     NUMERIC(14, 2) NOT NULL DEFAULT 0 CHECK (paid_amount >= 0),
    payment_method  VARCHAR(20)    NOT NULL DEFAULT 'CASH' CHECK (payment_method IN ('CASH', 'TRANSFER', 'CARD')),
    status          VARCHAR(20)    NOT NULL DEFAULT 'COMPLETED' CHECK (status IN ('COMPLETED', 'CANCELLED')),
    cancel_reason   TEXT,
    cancelled_by    BIGINT         REFERENCES users(id),
    cancelled_at    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_orders_created_at ON orders (created_at DESC);
CREATE INDEX idx_orders_status     ON orders (status);
CREATE INDEX idx_orders_customer   ON orders (customer_id);

CREATE TABLE order_items (
    id                    BIGSERIAL PRIMARY KEY,
    order_id              BIGINT         NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id            BIGINT         NOT NULL REFERENCES products(id),
    product_name_snapshot VARCHAR(200)   NOT NULL,
    quantity              INTEGER        NOT NULL CHECK (quantity > 0),
    unit_price            NUMERIC(14, 2) NOT NULL CHECK (unit_price >= 0),
    line_total            NUMERIC(14, 2) NOT NULL CHECK (line_total >= 0)
);

CREATE INDEX idx_order_items_order   ON order_items (order_id);
CREATE INDEX idx_order_items_product ON order_items (product_id);

CREATE TABLE inventory_transactions (
    id              BIGSERIAL PRIMARY KEY,
    product_id      BIGINT      NOT NULL REFERENCES products(id),
    tx_type         VARCHAR(20) NOT NULL CHECK (tx_type IN ('SALE_OUT', 'CANCEL_IN', 'IMPORT_IN', 'ADJUST')),
    quantity_delta  INTEGER     NOT NULL,
    stock_before    INTEGER     NOT NULL CHECK (stock_before >= 0),
    stock_after     INTEGER     NOT NULL CHECK (stock_after >= 0),
    reference_type  VARCHAR(30) NOT NULL,
    reference_id    BIGINT,
    reason          TEXT,
    performed_by    BIGINT      NOT NULL REFERENCES users(id),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_inv_tx_product_created ON inventory_transactions (product_id, created_at DESC);

CREATE TABLE audit_logs (
    id              BIGSERIAL PRIMARY KEY,
    user_id         BIGINT      REFERENCES users(id) ON DELETE SET NULL,
    username        VARCHAR(50),
    action          VARCHAR(60) NOT NULL,
    entity_type     VARCHAR(50) NOT NULL,
    entity_id       BIGINT,
    details         JSONB,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_audit_created ON audit_logs (created_at DESC);
