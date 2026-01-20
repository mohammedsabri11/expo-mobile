-- =====================================================
-- MAHAM EXHBO DATABASE SCHEMA
-- PostgreSQL Database Schema
-- =====================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- ENUMS (Custom Types)
-- =====================================================

-- User Roles
CREATE TYPE user_role AS ENUM ('admin', 'investor', 'tenant');

-- Event Status
CREATE TYPE event_status AS ENUM ('draft', 'active', 'completed', 'cancelled');

-- Listing Status
CREATE TYPE listing_status AS ENUM ('available', 'booked', 'unavailable', 'pending_approval');

-- Booking Status
CREATE TYPE booking_status AS ENUM ('pending', 'approved', 'rejected', 'paid', 'completed', 'cancelled');

-- Payment Status
CREATE TYPE payment_status AS ENUM ('pending', 'success', 'failed', 'refunded');

-- KYB Document Status
CREATE TYPE kyb_status AS ENUM ('pending', 'approved', 'rejected');


-- =====================================================
-- TABLE 1: users
-- =====================================================
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    role user_role DEFAULT 'tenant',
    is_active BOOLEAN DEFAULT true,
    is_verified BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);


-- =====================================================
-- TABLE 2: user_profiles
-- =====================================================
CREATE TABLE user_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    full_name_ar VARCHAR(255),
    full_name_en VARCHAR(255),
    avatar_url TEXT,
    national_id VARCHAR(50),
    company_name_ar VARCHAR(255),
    company_name_en VARCHAR(255),
    commercial_reg_number VARCHAR(100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_user_profiles_user_id ON user_profiles(user_id);


-- =====================================================
-- TABLE 3: refresh_tokens
-- =====================================================
CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token VARCHAR(255) NOT NULL UNIQUE,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_token ON refresh_tokens(token);


-- =====================================================
-- TABLE 4: events
-- =====================================================
CREATE TABLE events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    location_address_ar TEXT,
    location_address_en TEXT,
    cover_image_url TEXT,
    status event_status DEFAULT 'draft',
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_events_status ON events(status);
CREATE INDEX idx_events_start_date ON events(start_date);
CREATE INDEX idx_events_created_by ON events(created_by);


-- =====================================================
-- TABLE 5: event_maps
-- =====================================================
CREATE TABLE event_maps (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    name_ar VARCHAR(255),
    name_en VARCHAR(255),
    image_url TEXT,
    width INTEGER,
    height INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_event_maps_event_id ON event_maps(event_id);


-- =====================================================
-- TABLE 6: zones
-- =====================================================
CREATE TABLE zones (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    map_id UUID NOT NULL REFERENCES event_maps(id) ON DELETE CASCADE,
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    zone_type VARCHAR(100),
    description_ar TEXT,
    description_en TEXT,
    svg_path_data TEXT,
    color_hex VARCHAR(10) DEFAULT '#3B82F6',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_zones_map_id ON zones(map_id);


-- =====================================================
-- TABLE 7: listings
-- =====================================================
CREATE TABLE listings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    investor_id UUID NOT NULL REFERENCES users(id),
    zone_id UUID NOT NULL REFERENCES zones(id),
    unit_number VARCHAR(50) NOT NULL,
    area_sqm DECIMAL(10, 2),
    base_price DECIMAL(12, 2) NOT NULL,
    currency VARCHAR(10) DEFAULT 'SAR',
    description_ar TEXT,
    description_en TEXT,
    amenities JSONB DEFAULT '[]',
    restrictions JSONB DEFAULT '[]',
    operating_hours JSONB,
    status listing_status DEFAULT 'pending_approval',
    position_on_map JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_listings_investor_id ON listings(investor_id);
CREATE INDEX idx_listings_zone_id ON listings(zone_id);
CREATE INDEX idx_listings_status ON listings(status);


-- =====================================================
-- TABLE 8: listing_images
-- =====================================================
CREATE TABLE listing_images (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    listing_id UUID NOT NULL REFERENCES listings(id) ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    is_primary BOOLEAN DEFAULT false,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_listing_images_listing_id ON listing_images(listing_id);


-- =====================================================
-- TABLE 9: bookings
-- =====================================================
CREATE TABLE bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    listing_id UUID NOT NULL REFERENCES listings(id),
    tenant_id UUID NOT NULL REFERENCES users(id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    total_price DECIMAL(12, 2) NOT NULL,
    commission_rate DECIMAL(5, 2) DEFAULT 10,
    commission_amount DECIMAL(12, 2),
    vat_rate DECIMAL(5, 2) DEFAULT 15,
    vat_amount DECIMAL(12, 2),
    status booking_status DEFAULT 'pending',
    notes TEXT,
    contract_url TEXT,
    investor_response_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_bookings_listing_id ON bookings(listing_id);
CREATE INDEX idx_bookings_tenant_id ON bookings(tenant_id);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_dates ON bookings(start_date, end_date);


-- =====================================================
-- TABLE 10: reviews
-- =====================================================
CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID NOT NULL UNIQUE REFERENCES bookings(id) ON DELETE CASCADE,
    reviewer_id UUID NOT NULL REFERENCES users(id),
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_reviews_booking_id ON reviews(booking_id);
CREATE INDEX idx_reviews_reviewer_id ON reviews(reviewer_id);


-- =====================================================
-- TABLE 11: payments
-- =====================================================
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID NOT NULL REFERENCES bookings(id),
    amount DECIMAL(12, 2) NOT NULL,
    currency VARCHAR(10) DEFAULT 'SAR',
    payment_method VARCHAR(50),
    gateway VARCHAR(50) DEFAULT 'mock',
    gateway_transaction_id VARCHAR(255),
    gateway_response JSONB,
    status payment_status DEFAULT 'pending',
    paid_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_payments_booking_id ON payments(booking_id);
CREATE INDEX idx_payments_status ON payments(status);


-- =====================================================
-- TABLE 12: kyb_documents
-- =====================================================
CREATE TABLE kyb_documents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    document_type VARCHAR(100) NOT NULL,
    document_url TEXT NOT NULL,
    status kyb_status DEFAULT 'pending',
    review_notes TEXT,
    reviewed_at TIMESTAMP WITH TIME ZONE,
    reviewed_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_kyb_documents_user_id ON kyb_documents(user_id);
CREATE INDEX idx_kyb_documents_status ON kyb_documents(status);


-- =====================================================
-- TABLE 13: audit_logs (سجل التدقيق)
-- =====================================================

-- Audit Action Types
CREATE TYPE audit_action AS ENUM (
    -- Users
    'user_login',
    'user_logout',
    'user_register',
    'user_update',
    'user_deactivate',
    -- Bookings
    'booking_create',
    'booking_update',
    'booking_cancel',
    'booking_approve',
    'booking_reject',
    -- Listings
    'listing_create',
    'listing_update',
    'listing_approve',
    'listing_reject',
    -- Payments
    'payment_initiate',
    'payment_success',
    'payment_fail',
    'payment_refund',
    -- KYB Documents
    'kyb_submit',
    'kyb_approve',
    'kyb_reject',
    -- Events
    'event_create',
    'event_update',
    'event_publish',
    -- System
    'system_error',
    'api_call',
    'permission_change'
);

-- Entity Types
CREATE TYPE entity_type AS ENUM (
    'user',
    'profile',
    'listing',
    'booking',
    'payment',
    'review',
    'kyb_document',
    'event',
    'zone',
    'notification'
);

CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    -- Who performed the action
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    user_role user_role,

    -- What was done
    action audit_action NOT NULL,
    entity_type entity_type NOT NULL,
    entity_id UUID,

    -- Before/after data
    old_values JSONB,
    new_values JSONB,
    changed_fields TEXT[],

    -- Action details
    description_ar TEXT,
    description_en TEXT,

    -- Tracking info
    ip_address VARCHAR(45),
    user_agent TEXT,
    request_method VARCHAR(10),
    request_path VARCHAR(500),
    request_params JSONB,

    -- Errors
    error_code VARCHAR(50),
    error_message TEXT,
    stack_trace TEXT,

    -- Timestamp
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at DESC);
CREATE INDEX idx_audit_logs_ip_address ON audit_logs(ip_address);
CREATE INDEX idx_audit_logs_error_code ON audit_logs(error_code) WHERE error_code IS NOT NULL;


-- =====================================================
-- FUNCTION: Log Audit Event
-- =====================================================
CREATE OR REPLACE FUNCTION log_audit_event(
    p_user_id UUID,
    p_action audit_action,
    p_entity_type entity_type,
    p_entity_id UUID DEFAULT NULL,
    p_old_values JSONB DEFAULT NULL,
    p_new_values JSONB DEFAULT NULL,
    p_description_ar TEXT DEFAULT NULL,
    p_description_en TEXT DEFAULT NULL,
    p_ip_address VARCHAR(45) DEFAULT NULL,
    p_user_agent TEXT DEFAULT NULL,
    p_request_method VARCHAR(10) DEFAULT NULL,
    p_request_path VARCHAR(500) DEFAULT NULL,
    p_request_params JSONB DEFAULT NULL,
    p_error_code VARCHAR(50) DEFAULT NULL,
    p_error_message TEXT DEFAULT NULL
) RETURNS UUID AS $$
DECLARE
    v_audit_id UUID;
    v_user_role user_role;
    v_changed_fields TEXT[];
BEGIN
    SELECT role INTO v_user_role FROM users WHERE id = p_user_id;

    IF p_old_values IS NOT NULL AND p_new_values IS NOT NULL THEN
        SELECT array_agg(key) INTO v_changed_fields
        FROM (
            SELECT key FROM jsonb_each(p_old_values)
            UNION
            SELECT key FROM jsonb_each(p_new_values)
        ) AS all_keys;
    END IF;

    INSERT INTO audit_logs (
        user_id, user_role, action, entity_type, entity_id,
        old_values, new_values, changed_fields,
        description_ar, description_en,
        ip_address, user_agent, request_method, request_path, request_params,
        error_code, error_message, created_at
    ) VALUES (
        p_user_id, v_user_role, p_action, p_entity_type, p_entity_id,
        p_old_values, p_new_values, v_changed_fields,
        p_description_ar, p_description_en,
        p_ip_address, p_user_agent, p_request_method, p_request_path, p_request_params,
        p_error_code, p_error_message, CURRENT_TIMESTAMP
    ) RETURNING id INTO v_audit_id;

    RETURN v_audit_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- =====================================================
-- TRIGGERS: Automatic Audit Logging
-- =====================================================

-- Trigger for users table
CREATE OR REPLACE FUNCTION audit_users_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        PERFORM log_audit_event(
            NEW.id, 'user_register', 'user', NEW.id,
            NULL, row_to_json(NEW)::jsonb,
            'تم تسجيل مستخدم جديد', 'New user registered'
        );
    ELSIF TG_OP = 'UPDATE' THEN
        PERFORM log_audit_event(
            NEW.id, 'user_update', 'user', NEW.id,
            row_to_json(OLD)::jsonb, row_to_json(NEW)::jsonb,
            'تم تحديث بيانات المستخدم', 'User data updated'
        );
    ELSIF TG_OP = 'DELETE' THEN
        PERFORM log_audit_event(
            OLD.id, 'user_deactivate', 'user', OLD.id,
            row_to_json(OLD)::jsonb, NULL,
            'تم إلغاء تنشيط المستخدم', 'User deactivated'
        );
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_audit_users
AFTER INSERT OR UPDATE OR DELETE ON users
FOR EACH ROW EXECUTE FUNCTION audit_users_changes();


-- Trigger for bookings table
CREATE OR REPLACE FUNCTION audit_bookings_changes()
RETURNS TRIGGER AS $$
DECLARE
    v_action audit_action;
    v_desc_ar TEXT;
    v_desc_en TEXT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_action := 'booking_create';
        v_desc_ar := 'تم إنشاء حجز جديد';
        v_desc_en := 'New booking created';
    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.status != OLD.status THEN
            v_desc_ar := 'تم تغيير حالة الحجز من ' || OLD.status || ' إلى ' || NEW.status;
            v_desc_en := 'Booking status changed from ' || OLD.status || ' to ' || NEW.status;

            CASE NEW.status
                WHEN 'approved' THEN v_action := 'booking_approve';
                WHEN 'rejected' THEN v_action := 'booking_reject';
                WHEN 'cancelled' THEN v_action := 'booking_cancel';
                ELSE v_action := 'booking_update';
            END CASE;
        ELSE
            v_action := 'booking_update';
            v_desc_ar := 'تم تحديث بيانات الحجز';
            v_desc_en := 'Booking data updated';
        END IF;
    END IF;

    PERFORM log_audit_event(
        NEW.tenant_id, v_action, 'booking', NEW.id,
        CASE WHEN TG_OP = 'UPDATE' THEN row_to_json(OLD)::jsonb ELSE NULL END,
        row_to_json(NEW)::jsonb, v_desc_ar, v_desc_en
    );

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_audit_bookings
AFTER INSERT OR UPDATE ON bookings
FOR EACH ROW EXECUTE FUNCTION audit_bookings_changes();


-- Trigger for listings table
CREATE OR REPLACE FUNCTION audit_listings_changes()
RETURNS TRIGGER AS $$
DECLARE
    v_action audit_action;
    v_desc_ar TEXT;
    v_desc_en TEXT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_action := 'listing_create';
        v_desc_ar := 'تم إنشاء موقع جديد';
        v_desc_en := 'New listing created';
    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.status != OLD.status THEN
            v_desc_ar := 'تم تغيير حالة الموقع من ' || OLD.status || ' إلى ' || NEW.status;
            v_desc_en := 'Listing status changed from ' || OLD.status || ' to ' || NEW.status;

            CASE NEW.status
                WHEN 'available' THEN v_action := 'listing_approve';
                WHEN 'unavailable' THEN v_action := 'listing_reject';
                ELSE v_action := 'listing_update';
            END CASE;
        ELSE
            v_action := 'listing_update';
            v_desc_ar := 'تم تحديث بيانات الموقع';
            v_desc_en := 'Listing data updated';
        END IF;
    END IF;

    PERFORM log_audit_event(
        NEW.investor_id, v_action, 'listing', NEW.id,
        CASE WHEN TG_OP = 'UPDATE' THEN row_to_json(OLD)::jsonb ELSE NULL END,
        row_to_json(NEW)::jsonb, v_desc_ar, v_desc_en
    );

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_audit_listings
AFTER INSERT OR UPDATE ON listings
FOR EACH ROW EXECUTE FUNCTION audit_listings_changes();


-- Trigger for payments table
CREATE OR REPLACE FUNCTION audit_payments_changes()
RETURNS TRIGGER AS $$
DECLARE
    v_action audit_action;
    v_desc_ar TEXT;
    v_desc_en TEXT;
    v_user_id UUID;
BEGIN
    SELECT tenant_id INTO v_user_id FROM bookings WHERE id = NEW.booking_id;

    IF TG_OP = 'INSERT' THEN
        v_action := 'payment_initiate';
        v_desc_ar := 'تم بدء عملية دفع جديدة';
        v_desc_en := 'New payment initiated';
    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.status != OLD.status THEN
            CASE NEW.status
                WHEN 'success' THEN
                    v_action := 'payment_success';
                    v_desc_ar := 'تم الدفع بنجاح';
                    v_desc_en := 'Payment successful';
                WHEN 'failed' THEN
                    v_action := 'payment_fail';
                    v_desc_ar := 'فشلت عملية الدفع';
                    v_desc_en := 'Payment failed';
                WHEN 'refunded' THEN
                    v_action := 'payment_refund';
                    v_desc_ar := 'تم استرداد المبلغ';
                    v_desc_en := 'Payment refunded';
                ELSE
                    v_action := 'payment_initiate';
                    v_desc_ar := 'تم تحديث حالة الدفع';
                    v_desc_en := 'Payment status updated';
            END CASE;
        END IF;
    END IF;

    IF v_action IS NOT NULL THEN
        PERFORM log_audit_event(
            v_user_id, v_action, 'payment', NEW.id,
            CASE WHEN TG_OP = 'UPDATE' THEN row_to_json(OLD)::jsonb ELSE NULL END,
            row_to_json(NEW)::jsonb, v_desc_ar, v_desc_en
        );
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_audit_payments
AFTER INSERT OR UPDATE ON payments
FOR EACH ROW EXECUTE FUNCTION audit_payments_changes();


-- =====================================================
-- VIEW: Audit Logs Summary
-- =====================================================
CREATE VIEW audit_logs_summary AS
SELECT
    al.id,
    al.created_at,
    u.email as user_email,
    al.user_role,
    al.action,
    al.entity_type,
    al.entity_id,
    al.description_ar,
    al.description_en,
    al.ip_address,
    al.error_code
FROM audit_logs al
LEFT JOIN users u ON al.user_id = u.id
ORDER BY al.created_at DESC;


-- =====================================================
-- RELATIONSHIPS SUMMARY
-- =====================================================
-- users (1) --> (1) user_profiles
-- users (1) --> (N) refresh_tokens
-- users (1) --> (N) listings (as investor)
-- users (1) --> (N) bookings (as tenant)
-- users (1) --> (N) reviews (as reviewer)
-- users (1) --> (N) kyb_documents
-- users (1) --> (N) audit_logs
-- events (1) --> (N) event_maps
-- event_maps (1) --> (N) zones
-- zones (1) --> (N) listings
-- listings (1) --> (N) listing_images
-- listings (1) --> (N) bookings
-- bookings (1) --> (1) reviews
-- bookings (1) --> (N) payments
