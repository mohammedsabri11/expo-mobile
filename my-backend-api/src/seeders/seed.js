require('dotenv').config();
const bcrypt = require('bcrypt');
const { sequelize } = require('../config/database');
const { User, UserProfile, UserRole, Event, EventMap, Zone, Listing } = require('../models');

const seedData = {
  admins: [
    {
      email: 'admin@maham.sa',
      password: 'Admin@123',
      phone: '+966500000001',
      fullNameAr: 'مدير النظام',
      fullNameEn: 'System Admin',
    },
    {
      email: 'admin2@maham.sa',
      password: 'Admin@123',
      phone: '+966500000002',
      fullNameAr: 'مدير المحتوى',
      fullNameEn: 'Content Admin',
    },
    {
      email: 'admin3@maham.sa',
      password: 'Admin@123',
      phone: '+966500000003',
      fullNameAr: 'مدير الدعم',
      fullNameEn: 'Support Admin',
    },
  ],
  investors: [
    {
      email: 'investor1@maham.sa',
      password: 'Investor@123',
      phone: '+966511111111',
      fullNameAr: 'محمد أحمد العلي',
      fullNameEn: 'Mohammed Ahmed Al-Ali',
      companyNameAr: 'شركة العلي للاستثمار',
      companyNameEn: 'Al-Ali Investment Co.',
      commercialRegNumber: 'CR1010111111',
    },
    {
      email: 'investor2@maham.sa',
      password: 'Investor@123',
      phone: '+966522222222',
      fullNameAr: 'عبدالله سعد المالكي',
      fullNameEn: 'Abdullah Saad Al-Malki',
      companyNameAr: 'مؤسسة المالكي التجارية',
      companyNameEn: 'Al-Malki Trading Est.',
      commercialRegNumber: 'CR1010222222',
    },
    {
      email: 'investor3@maham.sa',
      password: 'Investor@123',
      phone: '+966533333333',
      fullNameAr: 'خالد عمر الحربي',
      fullNameEn: 'Khalid Omar Al-Harbi',
      companyNameAr: 'شركة الحربي للعقارات',
      companyNameEn: 'Al-Harbi Real Estate Co.',
      commercialRegNumber: 'CR1010333333',
    },
  ],
  tenants: [
    {
      email: 'tenant1@maham.sa',
      password: 'Tenant@123',
      phone: '+966544444444',
      fullNameAr: 'فهد سلطان الدوسري',
      fullNameEn: 'Fahad Sultan Al-Dosari',
    },
    {
      email: 'tenant2@maham.sa',
      password: 'Tenant@123',
      phone: '+966555555555',
      fullNameAr: 'سارة محمد الغامدي',
      fullNameEn: 'Sarah Mohammed Al-Ghamdi',
    },
    {
      email: 'tenant3@maham.sa',
      password: 'Tenant@123',
      phone: '+966566666666',
      fullNameAr: 'نورة عبدالرحمن الشهري',
      fullNameEn: 'Noura Abdulrahman Al-Shehri',
    },
  ],
  events: [
    {
      nameAr: 'موسم الرياض 2024',
      nameEn: 'Riyadh Season 2024',
      descriptionAr: 'أكبر موسم ترفيهي في المملكة العربية السعودية يضم فعاليات متنوعة من حفلات ومعارض وتجارب فريدة',
      descriptionEn: 'The largest entertainment season in Saudi Arabia featuring concerts, exhibitions, and unique experiences',
      locationAddressAr: 'الرياض، المملكة العربية السعودية',
      locationAddressEn: 'Riyadh, Saudi Arabia',
      startDate: new Date('2024-10-15'),
      endDate: new Date('2025-03-15'),
      status: 'active',
    },
    {
      nameAr: 'معرض جدة الدولي للكتاب',
      nameEn: 'Jeddah International Book Fair',
      descriptionAr: 'معرض سنوي يجمع أشهر دور النشر العربية والعالمية',
      descriptionEn: 'Annual fair gathering famous Arab and international publishing houses',
      locationAddressAr: 'جدة، المملكة العربية السعودية',
      locationAddressEn: 'Jeddah, Saudi Arabia',
      startDate: new Date('2024-12-01'),
      endDate: new Date('2024-12-15'),
      status: 'active',
    },
    {
      nameAr: 'مهرجان البحر الأحمر السينمائي',
      nameEn: 'Red Sea International Film Festival',
      descriptionAr: 'مهرجان سينمائي دولي يستضيف نجوم السينما العالمية',
      descriptionEn: 'International film festival hosting global cinema stars',
      locationAddressAr: 'جدة، المملكة العربية السعودية',
      locationAddressEn: 'Jeddah, Saudi Arabia',
      startDate: new Date('2024-11-28'),
      endDate: new Date('2024-12-07'),
      status: 'draft',
    },
  ],
  zones: [
    {
      nameAr: 'منطقة المطاعم',
      nameEn: 'Food Court Zone',
      descriptionAr: 'منطقة مخصصة للمطاعم والمقاهي',
      descriptionEn: 'Dedicated area for restaurants and cafes',
      totalListings: 20,
    },
    {
      nameAr: 'منطقة التسوق',
      nameEn: 'Shopping Zone',
      descriptionAr: 'منطقة للمتاجر والبوتيكات',
      descriptionEn: 'Area for shops and boutiques',
      totalListings: 30,
    },
    {
      nameAr: 'منطقة الترفيه',
      nameEn: 'Entertainment Zone',
      descriptionAr: 'منطقة الألعاب والترفيه',
      descriptionEn: 'Games and entertainment area',
      totalListings: 15,
    },
  ],
};

async function seed() {
  try {
    console.log('🌱 Starting database seeding...\n');

    // Connect to database
    await sequelize.authenticate();
    console.log('✅ Database connected\n');

    // Create users
    console.log('👥 Creating users...');
    const createdUsers = { admins: [], investors: [], tenants: [] };

    // Create Admins
    for (const admin of seedData.admins) {
      const passwordHash = await bcrypt.hash(admin.password, 10);
      const user = await User.create({
        email: admin.email.toLowerCase(),
        passwordHash,
        phone: admin.phone,
        role: UserRole.ADMIN,
        isActive: true,
        isVerified: true,
      });

      await UserProfile.create({
        userId: user.id,
        fullNameAr: admin.fullNameAr,
        fullNameEn: admin.fullNameEn,
      });

      createdUsers.admins.push(user);
      console.log(`   ✅ Admin: ${admin.email}`);
    }

    // Create Investors
    for (const investor of seedData.investors) {
      const passwordHash = await bcrypt.hash(investor.password, 10);
      const user = await User.create({
        email: investor.email.toLowerCase(),
        passwordHash,
        phone: investor.phone,
        role: UserRole.INVESTOR,
        isActive: true,
        isVerified: true,
      });

      await UserProfile.create({
        userId: user.id,
        fullNameAr: investor.fullNameAr,
        fullNameEn: investor.fullNameEn,
        companyNameAr: investor.companyNameAr,
        companyNameEn: investor.companyNameEn,
        commercialRegNumber: investor.commercialRegNumber,
      });

      createdUsers.investors.push(user);
      console.log(`   ✅ Investor: ${investor.email}`);
    }

    // Create Tenants
    for (const tenant of seedData.tenants) {
      const passwordHash = await bcrypt.hash(tenant.password, 10);
      const user = await User.create({
        email: tenant.email.toLowerCase(),
        passwordHash,
        phone: tenant.phone,
        role: UserRole.TENANT,
        isActive: true,
        isVerified: true,
      });

      await UserProfile.create({
        userId: user.id,
        fullNameAr: tenant.fullNameAr,
        fullNameEn: tenant.fullNameEn,
      });

      createdUsers.tenants.push(user);
      console.log(`   ✅ Tenant: ${tenant.email}`);
    }

    // Create Events
    console.log('\n📅 Creating events...');
    const createdEvents = [];
    for (const event of seedData.events) {
      const created = await Event.create(event);
      createdEvents.push(created);
      console.log(`   ✅ Event: ${event.nameEn}`);
    }

    // Create Event Maps for first event
    console.log('\n🗺️ Creating event maps...');
    const eventMap = await EventMap.create({
      eventId: createdEvents[0].id,
      nameAr: 'الخريطة الرئيسية',
      nameEn: 'Main Map',
      width: 1200,
      height: 800,
    });
    console.log(`   ✅ Event Map: ${eventMap.nameEn}`);

    // Create Zones for the event map
    console.log('\n📍 Creating zones...');
    const createdZones = [];
    for (const zone of seedData.zones) {
      const created = await Zone.create({
        ...zone,
        mapId: eventMap.id,
      });
      createdZones.push(created);
      console.log(`   ✅ Zone: ${zone.nameEn}`);
    }

    // Create sample listings for investors
    console.log('\n🏪 Creating listings...');
    const listingStatuses = ['available', 'available', 'available', 'booked'];

    for (let i = 0; i < createdUsers.investors.length; i++) {
      const investor = createdUsers.investors[i];
      const zone = createdZones[i % createdZones.length];

      for (let j = 1; j <= 3; j++) {
        const unitNum = `${String.fromCharCode(65 + i)}${j.toString().padStart(2, '0')}`;
        const listing = await Listing.create({
          investorId: investor.id,
          zoneId: zone.id,
          unitNumber: unitNum,
          areaSqm: 10 + (j * 5),
          basePrice: 500 + (i * 100) + (j * 50),
          currency: 'SAR',
          descriptionAr: `موقع مميز رقم ${unitNum} في ${seedData.zones[i % seedData.zones.length].nameAr} مناسب للأنشطة التجارية`,
          descriptionEn: `Premium location ${unitNum} in ${seedData.zones[i % seedData.zones.length].nameEn} suitable for commercial activities`,
          amenities: ['electricity', 'water', 'wifi'],
          status: listingStatuses[(i + j) % listingStatuses.length],
        });
        console.log(`   ✅ Listing: Unit ${listing.unitNumber}`);
      }
    }

    console.log('\n' + '='.repeat(50));
    console.log('🎉 Database seeding completed successfully!\n');
    console.log('📋 Test Accounts Summary:');
    console.log('='.repeat(50));
    console.log('\n🔴 ADMINS:');
    seedData.admins.forEach(a => {
      console.log(`   Email: ${a.email}`);
      console.log(`   Password: ${a.password}\n`);
    });
    console.log('🟢 INVESTORS:');
    seedData.investors.forEach(i => {
      console.log(`   Email: ${i.email}`);
      console.log(`   Password: ${i.password}\n`);
    });
    console.log('🔵 TENANTS:');
    seedData.tenants.forEach(t => {
      console.log(`   Email: ${t.email}`);
      console.log(`   Password: ${t.password}\n`);
    });
    console.log('='.repeat(50));

    process.exit(0);
  } catch (error) {
    console.error('❌ Seeding failed:', error);
    process.exit(1);
  }
}

// Run if called directly
if (require.main === module) {
  seed();
}

module.exports = { seed, seedData };
