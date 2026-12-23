import { ThrottlerException } from '@nestjs/throttler';

/** 429 d'un quota de robot de recherche ; `seconds` alimente Retry-After. */
export class SearchQuotaExceeded extends ThrottlerException {
  constructor(readonly seconds: number) {
    super();
  }
}
