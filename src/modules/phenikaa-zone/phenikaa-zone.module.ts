import { Module } from '@nestjs/common';
import { PhenikaaZoneController } from './phenikaa-zone.controller';
import { PhenikaaZoneService } from './phenikaa-zone.service';

@Module({
  controllers: [PhenikaaZoneController],
  providers: [PhenikaaZoneService],
  exports: [PhenikaaZoneService],
})
export class PhenikaaZoneModule {}
