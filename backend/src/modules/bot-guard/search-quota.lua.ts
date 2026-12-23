// All keys use one Redis Cluster slot. Never key by client IP or URL.
// KEYS: snapshot, global capacity, provider/global histories, provider/global
// concurrent requests, aggregate counters. ARGV: snapshot, unique id, limits.
export const RESERVE = `
local cfg = redis.call('GET',KEYS[1])
local capacity = redis.call('GET',KEYS[2])
if cfg ~= ARGV[1] or (capacity ~= 'normal' and capacity ~= 'reduced') then
  return {'ordinary',0}
end
local t = redis.call('TIME')
local now = t[1]*1000 + math.floor(t[2]/1000)
if now >= tonumber(ARGV[7]) or now < tonumber(ARGV[8]) then return {'ordinary',0} end
local retry, reason = 0, 'allowed'
local function waitFor(ms, why)
  if ms > retry then retry, reason = ms, why end
end
local function budget(limit)
  if capacity == 'reduced' then return math.max(1,math.floor(limit/2)) end
  return limit
end
local function check(history, active, limits, scope)
  redis.call('ZREMRANGEBYSCORE',history,'-inf',now-3600000)
  for i,window in ipairs({1000,60000,3600000}) do
    local limit = budget(limits[i])
    local count = redis.call('ZCOUNT',history,'('..(now-window),'+inf')
    if count >= limit then
      local oldest = redis.call('ZREVRANGE',history,limit-1,limit-1,'WITHSCORES')
      waitFor(tonumber(oldest[2])+window-now,scope..':'..window)
    end
  end
  -- No guessed lease expiry can release a request still running elsewhere.
  -- A lost release holds the slot until reconciliation; retry after one second.
  if redis.call('SCARD',active) >= budget(limits[4]) then
    waitFor(1000,scope..':busy')
  end
end
check(KEYS[3],KEYS[5],{tonumber(ARGV[3]),tonumber(ARGV[4]),tonumber(ARGV[5]),tonumber(ARGV[6])},'provider')
check(KEYS[4],KEYS[6],{2,50,2000,2},'global')
if retry == 0 then
  for i=3,4 do
    redis.call('ZADD',KEYS[i],now,ARGV[2])
    redis.call('PEXPIRE',KEYS[i],3601000)
    redis.call('SADD',KEYS[i+2],ARGV[2])
  end
end
redis.call('HINCRBY',KEYS[7],capacity..':'..reason,1)
redis.call('EXPIRE',KEYS[7],86400)
return {reason, math.ceil(retry/1000)}
`;

export const RELEASE = `
redis.call('SREM',KEYS[1],ARGV[1])
redis.call('SREM',KEYS[2],ARGV[1])
-- Only live admissions may trip the shared stop. No automatic restart.
if ARGV[4] == 'ENFORCE' and (tonumber(ARGV[2]) or 0) >= 500 then
  redis.call('SET',KEYS[4],'paused','XX')
end
redis.call('HINCRBY',KEYS[3],'finished:'..ARGV[2],1)
redis.call('HINCRBY',KEYS[3],'elapsed_ms',ARGV[3])
redis.call('EXPIRE',KEYS[3],86400)
return 1
`;
