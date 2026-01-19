import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { EventsModule } from './modules/events/events.module';
import { ZonesModule } from './modules/zones/zones.module';
import { ListingsModule } from './modules/listings/listings.module';
import { Event } from './modules/events/entities/event.entity';
import { EventMap } from './modules/events/entities/event-map.entity';
import { Zone } from './modules/zones/entities/zone.entity';
import { Listing } from './modules/listings/entities/listing.entity';
import { ListingImage } from './modules/listings/entities/listing-image.entity';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: ['.env.local', '.env'],
    }),

    TypeOrmModule.forRootAsync({
      imports: [ConfigModule],
      useFactory: (configService: ConfigService) => ({
        type: 'postgres',
        url: configService.get('DATABASE_URL'),
        entities: [Event, EventMap, Zone, Listing, ListingImage],
        synchronize: false,
        logging: configService.get('NODE_ENV') === 'development',
      }),
      inject: [ConfigService],
    }),

    EventsModule,
    ZonesModule,
    ListingsModule,
  ],
})
export class AppModule {}
