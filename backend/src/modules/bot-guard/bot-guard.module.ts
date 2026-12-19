import {
  Module,
  MiddlewareConsumer,
  NestModule,
  RequestMethod,
} from '@nestjs/common';
import { BotGuardService } from './bot-guard.service';
import { BotGuardMiddleware } from './bot-guard.middleware';
import { BotGuardController } from './bot-guard.controller';

import { SearchQuotaService } from './search-quota.service';

@Module({
  controllers: [BotGuardController],
  providers: [BotGuardService, SearchQuotaService],
  exports: [BotGuardService, SearchQuotaService],
})
export class BotGuardModule implements NestModule {
  configure(consumer: MiddlewareConsumer) {
    consumer
      .apply(BotGuardMiddleware)
      .forRoutes({ path: '{*path}', method: RequestMethod.ALL });
  }
}
