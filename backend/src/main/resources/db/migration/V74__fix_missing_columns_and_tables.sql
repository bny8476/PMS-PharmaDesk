-- V74: Fix missing columns and tables required by JPA entities and analytics service

-- 1. Table: medicines
ALTER TABLE medicines
ADD COLUMN IF NOT EXISTS medicine_code VARCHAR(100),
ADD COLUMN IF NOT EXISTS reorder_quantity INT DEFAULT 50,
ADD COLUMN IF NOT EXISTS supplier_vendor VARCHAR(255),
ADD COLUMN IF NOT EXISTS mrp DECIMAL(10,2),
ADD COLUMN IF NOT EXISTS storage_conditions VARCHAR(255),
ADD COLUMN IF NOT EXISTS schedule VARCHAR(50),
ADD COLUMN IF NOT EXISTS substitutes VARCHAR(500);

UPDATE medicines SET mrp = mrp_per_unit WHERE mrp IS NULL AND mrp_per_unit IS NOT NULL;
UPDATE medicines SET storage_conditions = storage_condition WHERE storage_conditions IS NULL AND storage_condition IS NOT NULL;
UPDATE medicines SET schedule = schedule_type WHERE schedule IS NULL AND schedule_type IS NOT NULL;
UPDATE medicines SET medicine_code = CONCAT('MED-', LPAD(id, 5, '0')) WHERE medicine_code IS NULL;

-- 2. Table: medicine_stocks
ALTER TABLE medicine_stocks
ADD COLUMN IF NOT EXISTS date_of_entry DATE DEFAULT (CURRENT_DATE);

UPDATE medicine_stocks SET date_of_entry = DATE(created_at) WHERE date_of_entry IS NULL;

-- 3. Table: suppliers
ALTER TABLE suppliers
ADD COLUMN IF NOT EXISTS contact_person_name VARCHAR(150),
ADD COLUMN IF NOT EXISTS designation VARCHAR(100),
ADD COLUMN IF NOT EXISTS mobile_number VARCHAR(50),
ADD COLUMN IF NOT EXISTS alternate_phone VARCHAR(50),
ADD COLUMN IF NOT EXISTS email_address VARCHAR(150),
ADD COLUMN IF NOT EXISTS country VARCHAR(100) DEFAULT 'India',
ADD COLUMN IF NOT EXISTS account_number VARCHAR(100),
ADD COLUMN IF NOT EXISTS bank_name VARCHAR(100),
ADD COLUMN IF NOT EXISTS branch VARCHAR(100),
ADD COLUMN IF NOT EXISTS payment_terms VARCHAR(100),
ADD COLUMN IF NOT EXISTS preferred_delivery_days VARCHAR(100),
ADD COLUMN IF NOT EXISTS notes TEXT;

UPDATE suppliers SET contact_person_name = contact_person WHERE contact_person_name IS NULL AND contact_person IS NOT NULL;
UPDATE suppliers SET mobile_number = mobile WHERE mobile_number IS NULL AND mobile IS NOT NULL;
UPDATE suppliers SET email_address = email WHERE email_address IS NULL AND email IS NOT NULL;
UPDATE suppliers SET account_number = bank_account WHERE account_number IS NULL AND bank_account IS NOT NULL;
UPDATE suppliers SET payment_terms = payment_terms_days WHERE payment_terms IS NULL AND payment_terms_days IS NOT NULL;

-- 4. Table: sales_line_items
ALTER TABLE sales_line_items
ADD COLUMN IF NOT EXISTS stock_id BIGINT,
ADD COLUMN IF NOT EXISTS created_by VARCHAR(100);

-- 5. Missing Tables
CREATE TABLE IF NOT EXISTS stock_adjustments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medicine_id BIGINT NOT NULL,
    medicine_stock_id BIGINT NOT NULL,
    batch_id BIGINT NOT NULL,
    adjustment_type VARCHAR(50) NOT NULL DEFAULT 'MANUAL',
    adjusted_quantity INT NOT NULL,
    reason VARCHAR(255),
    notes TEXT,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100),
    INDEX idx_sa_med (medicine_id),
    INDEX idx_sa_stock (medicine_stock_id)
);

CREATE TABLE IF NOT EXISTS stock_alerts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medicine_id BIGINT NOT NULL,
    alert_type VARCHAR(50),
    sent_to VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_sa_alert_med (medicine_id)
);

CREATE TABLE IF NOT EXISTS report_schedules (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    schedule_name VARCHAR(255) NOT NULL,
    report_type VARCHAR(100) NOT NULL,
    report_category VARCHAR(100),
    frequency VARCHAR(50) NOT NULL,
    cron_expression VARCHAR(100),
    delivery_time VARCHAR(20),
    channels VARCHAR(50),
    email_recipients VARCHAR(1000),
    whatsapp_numbers VARCHAR(500),
    file_formats VARCHAR(50),
    report_params VARCHAR(2000),
    is_active BOOLEAN DEFAULT TRUE,
    last_sent_at TIMESTAMP NULL,
    last_sent_status VARCHAR(50),
    last_sent_error VARCHAR(500),
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS return_to_suppliers (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    return_number VARCHAR(100) UNIQUE NOT NULL,
    supplier_id BIGINT NOT NULL,
    grn_id BIGINT NOT NULL,
    reason VARCHAR(255),
    status VARCHAR(50) NOT NULL DEFAULT 'INITIATED',
    expected_credit_value DECIMAL(19, 2),
    actual_credit_value DECIMAL(19, 2),
    transport_details VARCHAR(500),
    credit_note_number VARCHAR(100),
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS return_to_supplier_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    return_id BIGINT NOT NULL,
    medicine_id BIGINT NOT NULL,
    batch_number VARCHAR(100),
    return_quantity INT,
    unit_price DECIMAL(19, 2),
    line_total DECIMAL(19, 2),
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS supplier_invoices (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    invoice_number VARCHAR(100) NOT NULL,
    supplier_id BIGINT NOT NULL,
    purchase_order_id VARCHAR(36),
    grn_id BIGINT,
    invoice_date DATE,
    due_date DATE,
    subtotal DECIMAL(19, 2),
    tax_amount DECIMAL(19, 2),
    total_amount DECIMAL(19, 2),
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING_MATCH',
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS supplier_invoice_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    invoice_id BIGINT NOT NULL,
    medicine_id BIGINT NOT NULL,
    po_item_id BIGINT,
    grn_item_id BIGINT,
    billed_quantity INT,
    billed_price DECIMAL(19, 2),
    gst_percentage DOUBLE,
    line_total DECIMAL(19, 2),
    discrepancy_type VARCHAR(50),
    discrepancy_severity VARCHAR(50),
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS supplier_performance (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    supplier_id BIGINT NOT NULL,
    period_start DATE,
    period_end DATE,
    on_time_delivery_rate DOUBLE,
    order_fill_rate DOUBLE,
    quality_rejection_rate DOUBLE,
    price_variance_rate DOUBLE,
    invoice_accuracy_rate DOUBLE,
    return_rate DOUBLE,
    credit_note_response_days DOUBLE,
    overall_score DOUBLE,
    manual_notes VARCHAR(1000),
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS purchase_order_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    purchase_order_id VARCHAR(36) NOT NULL,
    medicine_id BIGINT NOT NULL,
    quantity INT NOT NULL,
    estimated_unit_price DECIMAL(19, 2),
    last_purchase_price DECIMAL(19, 2),
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100)
);
