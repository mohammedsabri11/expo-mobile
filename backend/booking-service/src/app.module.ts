import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { BookingsModule } from './modules/bookings/bookings.module';
import { Booking } from './modules/bookings/entities/booking.entity';
import { Review } from './modules/bookings/entities/review.entity';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRootAsync({
      imports: [ConfigModule],
      useFactory: (configService: ConfigService) => ({
        type: 'postgres',
        url: configService.get('DATABASE_URL'),
        entities: [Booking, Review],
        synchronize: false,
      }),
      inject: [ConfigService],
    }),
    BookingsModule,
  ],
})
export class AppModule {}
