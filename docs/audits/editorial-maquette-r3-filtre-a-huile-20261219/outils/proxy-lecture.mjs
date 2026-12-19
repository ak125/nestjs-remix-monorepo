// Proxy local de rendu (mandat KE), repris de la maquette R1 (#2210, outils/img-proxy.mjs).
// Il tient le rôle de Caddy/NestJS devant react-router-serve :
// - /img/* et GET|HEAD /api/* -> backend DEV 127.0.0.1:3000, en lecture seule ;
// - POST de télémétrie (/api/seo/cwv/beacon, /api/attribution/landing, /api/seo/runtime-event)
//   -> 204 local, non transmis ;
// - toute autre écriture /api -> 405 : rien n'est écrit sur le DEV partagé ;
// - le reste -> react-router-serve (:APP), qui sert le build de la branche.
// L'en-tête Host reçu est transmis tel quel à l'app : ses loaders résolvent l'API interne
// sur l'origine de la requête, donc leurs lectures repassent par ce proxy.
import http from "node:http";

const LISTEN = Number(process.env.LISTEN || 3027);
const APP = Number(process.env.APP || 3028);
const DEV = Number(process.env.DEV || 3000);
const TELEMETRY = [
  "/api/seo/cwv/beacon",
  "/api/attribution/landing",
  "/api/seo/runtime-event",
];
const READ = ["GET", "HEAD"];

http
  .createServer((req, res) => {
    const p = req.url.split("?")[0];
    const toDev = p.startsWith("/img/") || p.startsWith("/api/");
    if (toDev && !READ.includes(req.method)) {
      req.resume();
      res.writeHead(TELEMETRY.includes(p) ? 204 : 405);
      return res.end();
    }
    const port = toDev ? DEV : APP;
    const up = http.request(
      {
        host: "127.0.0.1",
        port,
        path: req.url,
        method: req.method,
        headers: toDev ? { ...req.headers, host: `127.0.0.1:${port}` } : req.headers,
      },
      (r) => {
        res.writeHead(r.statusCode, r.headers);
        r.pipe(res);
      },
    );
    up.on("error", () => {
      res.writeHead(502);
      res.end();
    });
    req.pipe(up);
  })
  .listen(LISTEN, "127.0.0.1", () =>
    console.log(
      `proxy :${LISTEN} -> app :${APP} ; /img et GET /api -> :${DEV} ; télémétrie POST -> 204 local`,
    ),
  );
