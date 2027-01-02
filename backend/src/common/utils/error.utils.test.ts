import { getErrorMessage, getErrorStack, serializeError } from './error.utils';

describe('getErrorMessage', () => {
  const cases: [string, unknown, string][] = [
    ['une Error', new TypeError('panne'), 'panne'],
    ['une chaîne', 'panne', 'panne'],
    ['un objet portant message', { message: 'panne' }, 'panne'],
    ['un message non textuel', { message: 42 }, '42'],
    ['un objet sans message', { code: 1 }, '[object Object]'],
    ['null', null, 'null'],
    ['undefined', undefined, 'undefined'],
  ];

  it.each(cases)('%s', (_label, error, expected) => {
    expect(getErrorMessage(error)).toBe(expected);
  });
});

describe('serializeError', () => {
  it('reprend le message et la stack d’une Error', () => {
    const error = new Error('panne');
    expect(typeof error.stack).toBe('string');
    expect(serializeError(error)).toStrictEqual({
      message: 'panne',
      stack: error.stack,
    });
  });

  it('garde la clé stack à undefined hors Error, absente du JSON', () => {
    const serialized = serializeError('panne');
    expect(Object.keys(serialized)).toEqual(['message', 'stack']);
    expect(serialized).toStrictEqual({ message: 'panne', stack: undefined });
    expect(JSON.stringify(serialized)).toBe('{"message":"panne"}');
  });

  it('garde la même forme pour une Error sans stack', () => {
    const error = new Error('panne');
    delete error.stack;
    expect(getErrorStack(error)).toBeUndefined();
    expect(serializeError(error)).toStrictEqual({
      message: 'panne',
      stack: undefined,
    });
  });
});
