-- =====================================================
-- SEED DATA FOR DEVELOPMENT
-- =====================================================

-- Insert Admin User (password: Admin@123)
INSERT INTO users (id, email, password_hash, phone, role, is_active, is_verified) VALUES
('a0000000-0000-0000-0000-000000000001', 'admin@mahamexhbo.sa', '$2b$10$8K1p/a0dL1LXMIgoEDFrwOfMQZgw8M7zTxuK0zQEE2p4.T2XjYHDi', '+966500000001', 'admin', true, true);

INSERT INTO user_profiles (user_id, full_name_ar, full_name_en) VALUES
('a0000000-0000-0000-0000-000000000001', 'مدير النظام', 'System Admin');

-- Insert Sample Investor (password: Investor@123)
INSERT INTO users (id, email, password_hash, phone, role, is_active, is_verified) VALUES
('b0000000-0000-0000-0000-000000000001', 'investor@example.com', '$2b$10$8K1p/a0dL1LXMIgoEDFrwOfMQZgw8M7zTxuK0zQEE2p4.T2XjYHDi', '+966500000002', 'investor', true, true);

INSERT INTO user_profiles (user_id, full_name_ar, full_name_en, company_name_ar, company_name_en, commercial_register) VALUES
('b0000000-0000-0000-0000-000000000001', 'أحمد محمد', 'Ahmed Mohammed', 'شركة الاستثمار للفعاليات', 'Events Investment Co.', '1010000001');

-- Insert Sample Tenant (password: Tenant@123)
INSERT INTO users (id, email, password_hash, phone, role, is_active, is_verified) VALUES
('c0000000-0000-0000-0000-000000000001', 'tenant@example.com', '$2b$10$8K1p/a0dL1LXMIgoEDFrwOfMQZgw8M7zTxuK0zQEE2p4.T2XjYHDi', '+966500000003', 'tenant', true, true);

INSERT INTO user_profiles (user_id, full_name_ar, full_name_en) VALUES
('c0000000-0000-0000-0000-000000000001', 'سارة أحمد', 'Sara Ahmed');

-- =====================================================
-- SAMPLE EVENTS
-- =====================================================

INSERT INTO events (id, name_ar, name_en, description_ar, description_en, start_date, end_date, location_address_ar, location_address_en, status, created_by) VALUES
('e0000000-0000-0000-0000-000000000001',
 'بوليفارد وورلد',
 'Boulevard World',
 'وجهة ترفيهية عالمية تضم مناطق ثقافية متنوعة من حول العالم',
 'A global entertainment destination featuring diverse cultural zones from around the world',
 '2024-10-15', '2025-03-31',
 'طريق الأمير محمد بن سلمان، الرياض',
 'Prince Mohammed bin Salman Road, Riyadh',
 'active',
 'a0000000-0000-0000-0000-000000000001'),

('e0000000-0000-0000-0000-000000000002',
 'موسم الرياض - بوليفارد سيتي',
 'Riyadh Season - Boulevard City',
 'منطقة ترفيهية متكاملة تضم مطاعم ومتاجر وأنشطة ترفيهية',
 'An integrated entertainment zone with restaurants, shops and activities',
 '2024-11-01', '2025-02-28',
 'بوليفارد سيتي، الرياض',
 'Boulevard City, Riyadh',
 'active',
 'a0000000-0000-0000-0000-000000000001'),

('e0000000-0000-0000-0000-000000000003',
 'على خطاه',
 'In His Footsteps',
 'معرض تفاعلي يروي السيرة النبوية الشريفة',
 'An interactive exhibition narrating the Prophet\'s biography',
 '2024-09-01', '2025-06-30',
 'الرياض',
 'Riyadh',
 'active',
 'a0000000-0000-0000-0000-000000000001');

-- =====================================================
-- SAMPLE MAPS
-- =====================================================

INSERT INTO event_maps (id, event_id, name_ar, name_en, floor_number) VALUES
('m0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001', 'الخريطة الرئيسية', 'Main Map', 1),
('m0000000-0000-0000-0000-000000000002', 'e0000000-0000-0000-0000-000000000002', 'الخريطة الرئيسية', 'Main Map', 1),
('m0000000-0000-0000-0000-000000000003', 'e0000000-0000-0000-0000-000000000003', 'الخريطة الرئيسية', 'Main Map', 1);

-- =====================================================
-- SAMPLE ZONES
-- =====================================================

-- Boulevard World Zones
INSERT INTO zones (id, map_id, name_ar, name_en, zone_type, description_ar, description_en, color_hex) VALUES
('z0000000-0000-0000-0000-000000000001', 'm0000000-0000-0000-0000-000000000001', 'المنطقة الأمريكية', 'American Zone', 'entertainment', 'منطقة مستوحاة من الثقافة الأمريكية', 'Zone inspired by American culture', '#EF4444'),
('z0000000-0000-0000-0000-000000000002', 'm0000000-0000-0000-0000-000000000001', 'المنطقة الآسيوية', 'Asian Zone', 'entertainment', 'منطقة مستوحاة من الثقافة الآسيوية', 'Zone inspired by Asian culture', '#F59E0B'),
('z0000000-0000-0000-0000-000000000003', 'm0000000-0000-0000-0000-000000000001', 'منطقة المطاعم', 'Food Court', 'food_court', 'منطقة تضم مجموعة متنوعة من المطاعم', 'Area with variety of restaurants', '#10B981'),
('z0000000-0000-0000-0000-000000000004', 'm0000000-0000-0000-0000-000000000001', 'المنطقة التجارية', 'Retail Zone', 'retail', 'منطقة للمحلات التجارية والتسوق', 'Shopping and retail area', '#3B82F6');

-- Boulevard City Zones
INSERT INTO zones (id, map_id, name_ar, name_en, zone_type, description_ar, description_en, color_hex) VALUES
('z0000000-0000-0000-0000-000000000005', 'm0000000-0000-0000-0000-000000000002', 'المدخل الرئيسي', 'Main Entrance', 'services', 'منطقة المدخل الرئيسي', 'Main entrance area', '#8B5CF6'),
('z0000000-0000-0000-0000-000000000006', 'm0000000-0000-0000-0000-000000000002', 'ساحة الفعاليات', 'Events Plaza', 'entertainment', 'ساحة الفعاليات والعروض', 'Events and shows plaza', '#EC4899');

-- =====================================================
-- SAMPLE LISTINGS
-- =====================================================

INSERT INTO listings (id, investor_id, zone_id, unit_number, area_sqm, base_price, description_ar, description_en, amenities, status) VALUES
('l0000000-0000-0000-0000-000000000001',
 'b0000000-0000-0000-0000-000000000001',
 'z0000000-0000-0000-0000-000000000003',
 'F-101',
 25.00,
 50000.00,
 'موقع مميز في منطقة المطاعم بمساحة 25 متر مربع',
 'Premium location in food court area with 25 sqm',
 '["wifi", "electricity", "water", "ac"]',
 'available'),

('l0000000-0000-0000-0000-000000000002',
 'b0000000-0000-0000-0000-000000000001',
 'z0000000-0000-0000-0000-000000000003',
 'F-102',
 20.00,
 40000.00,
 'موقع جيد في منطقة المطاعم بمساحة 20 متر مربع',
 'Good location in food court area with 20 sqm',
 '["wifi", "electricity", "water"]',
 'available'),

('l0000000-0000-0000-0000-000000000003',
 'b0000000-0000-0000-0000-000000000001',
 'z0000000-0000-0000-0000-000000000004',
 'R-201',
 30.00,
 60000.00,
 'محل تجاري في المنطقة التجارية الرئيسية',
 'Retail shop in main commercial zone',
 '["wifi", "electricity", "ac", "storage"]',
 'available'),

('l0000000-0000-0000-0000-000000000004',
 'b0000000-0000-0000-0000-000000000001',
 'z0000000-0000-0000-0000-000000000001',
 'A-301',
 15.00,
 35000.00,
 'بوث في المنطقة الأمريكية',
 'Booth in American Zone',
 '["wifi", "electricity"]',
 'available');

-- =====================================================
-- SAMPLE LISTING IMAGES
-- =====================================================

INSERT INTO listing_images (listing_id, image_url, is_primary, sort_order) VALUES
('l0000000-0000-0000-0000-000000000001', 'https://placehold.co/800x600/3B82F6/FFFFFF?text=Booth+F-101', true, 0),
('l0000000-0000-0000-0000-000000000002', 'https://placehold.co/800x600/10B981/FFFFFF?text=Booth+F-102', true, 0),
('l0000000-0000-0000-0000-000000000003', 'https://placehold.co/800x600/F59E0B/FFFFFF?text=Shop+R-201', true, 0),
('l0000000-0000-0000-0000-000000000004', 'https://placehold.co/800x600/EF4444/FFFFFF?text=Booth+A-301', true, 0);
