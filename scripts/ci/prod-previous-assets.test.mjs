/**
 * Behavioural proof that a deploy keeps the scripts of the version it replaces.
 *
 * EXECUTES `prod-previous-assets.sh` against a stubbed `docker`, then checks the
 * wiring: called before the app container is stopped (deploy and rollback), the
 * kept directory mounted read-only in the app, no long cache on a missing script.
 * Serving the kept files is proven in backend/src/config/static-assets.test.ts.
 *
 * Run: node --test scripts/ci/prod-previous-assets.test.mjs
 */
import { after, test, describe } from "node:test";
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import {
  chmodSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  readdirSync,
  rmSync,
  statSync,
  utimesSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const SCRIPT_DIR = dirname(fileURLToPath(import.meta.url));
const SCRIPT = join(SCRIPT_DIR, "prod-previous-assets.sh");
const read = (path) => readFileSync(join(SCRIPT_DIR, "../..", path), "utf8");
const HOUR_MS = 3_600_000;

// `cp <container>:<path> <dest>` copies the assets directory of the fake version.
const DOCKER_STUB = `#!/usr/bin/env bash
echo "$*" >> "$DOCKER_LOG"
case "$1" in
  inspect) [ -d "$STUB_ASSETS" ] || exit 1 ;;
  cp) [ "$STUB_CP_FAILS" = 1 ] && exit 1; cp -r "$STUB_ASSETS" "$3/" ;;
esac
exit 0
`;

const hosts = [];
after(() =>
  hosts.forEach((dir) => rmSync(dir, { recursive: true, force: true })),
);

/** A PROD directory; deploy(files) replaces a version that served these files. */
function prodHost() {
  const dir = mkdtempSync(join(tmpdir(), "prod-previous-assets-"));
  hosts.push(dir);
  const prod = join(dir, "production");
  const kept = join(prod, "previous-assets");
  mkdirSync(prod);
  writeFileSync(join(dir, "docker"), DOCKER_STUB);
  chmodSync(join(dir, "docker"), 0o755);
  let version = 0;
  return {
    prod,
    kept,
    files: () => (existsSync(kept) ? readdirSync(kept).sort() : null),
    content: (name) => readFileSync(join(kept, name), "utf8"),
    ageHours: (name) =>
      (Date.now() - statSync(join(kept, name)).mtimeMs) / HOUR_MS,
    age: (name, hours) => {
      const at = new Date(Date.now() - hours * HOUR_MS);
      utimesSync(join(kept, name), at, at);
    },
    calls: () =>
      readFileSync(join(dir, "docker.log"), "utf8").trim().split("\n"),
    deploy(files, env = {}) {
      const assets = join(dir, `v${++version}`, "assets");
      if (files) {
        mkdirSync(assets, { recursive: true });
        for (const [name, content] of Object.entries(files)) {
          writeFileSync(join(assets, name), content);
          // Files baked in an image keep the date of the build.
          const built = new Date(Date.now() - 90 * HOUR_MS);
          utimesSync(join(assets, name), built, built);
        }
      }
      return spawnSync("bash", [SCRIPT], {
        cwd: prod,
        encoding: "utf8",
        env: {
          ...process.env,
          PATH: `${dir}:${process.env.PATH}`,
          DOCKER_LOG: join(dir, "docker.log"),
          STUB_ASSETS: assets,
          STUB_CP_FAILS: "0",
          ...env,
        },
      });
    },
  };
}

describe("prod-previous-assets.sh", () => {
  test("keeps the scripts of the replaced version, from the first deploy on", () => {
    const host = prodHost();
    const r = host.deploy({ "a-1.js": "a1", "commun-1.js": "c" });
    assert.equal(r.status, 0, r.stderr);
    assert.deepEqual(host.files(), ["a-1.js", "commun-1.js"]);
    assert.ok(
      host.ageHours("a-1.js") < 1,
      "48 h run from the replacement, not from the build",
    );
    assert.equal(
      statSync(join(host.kept, "a-1.js")).mode & 0o444,
      0o444,
      "readable by the app user",
    );
    assert.equal(statSync(host.kept).mode & 0o755, 0o755);
    assert.deepEqual(
      readdirSync(host.prod),
      ["previous-assets"],
      "no temporary directory left",
    );
  });

  test("keeps several versions, and drops only files replaced more than 48 h ago", () => {
    const host = prodHost();
    host.deploy({ "a-1.js": "a1", "commun-1.js": "c" });
    host.age("a-1.js", 49);
    host.age("commun-1.js", 49);
    host.deploy({ "a-2.js": "a2", "commun-1.js": "c" });
    assert.deepEqual(
      host.files(),
      ["a-2.js", "commun-1.js"],
      "a file still served is kept",
    );
    assert.ok(host.ageHours("commun-1.js") < 1);
    host.age("a-2.js", 47);
    host.deploy({ "a-3.js": "a3" });
    assert.deepEqual(host.files(), ["a-2.js", "a-3.js", "commun-1.js"]);
  });

  test("never replaces a kept file by a different content of the same name", () => {
    const host = prodHost();
    host.deploy({ "a-1.js": "premier" });
    const r = host.deploy({ "a-1.js": "second", "b-1.js": "b" });
    assert.equal(r.status, 0, r.stderr);
    assert.equal(host.content("a-1.js"), "premier");
    assert.equal(host.content("b-1.js"), "b");
    assert.match(r.stdout, /::warning::.*a-1\.js/);
  });

  test("no container (first deploy of a host): empty directory, success", () => {
    const host = prodHost();
    const r = host.deploy(null);
    assert.equal(r.status, 0, r.stderr);
    assert.deepEqual(host.files(), []);
    assert.ok(!host.calls().some((c) => c.startsWith("cp ")));
  });

  test("bounded: over the size limit, or on a failed copy, it fails and keeps what it had", () => {
    const host = prodHost();
    host.deploy({ "a-1.js": "a1" });
    const big = host.deploy(
      { "gros-1.js": "x".repeat(2_000_000) },
      { PREVIOUS_ASSETS_MAX_MB: "1" },
    );
    assert.notEqual(big.status, 0);
    const failed = host.deploy({ "b-1.js": "b" }, { STUB_CP_FAILS: "1" });
    assert.notEqual(failed.status, 0);
    assert.deepEqual(host.files(), ["a-1.js"]);
    assert.deepEqual(readdirSync(host.prod), ["previous-assets"]);
  });

  test("only reads from Docker", () => {
    const host = prodHost();
    host.deploy({ "a-1.js": "a1" });
    for (const call of host.calls()) assert.match(call, /^(inspect|cp) /);
  });
});

describe("wiring", () => {
  const release = read(".github/workflows/release-prod.yml");
  const deploy = release.slice(
    release.indexOf("- name: 🚀 Deploy to PROD"),
    release.indexOf("- name: ✅ Validate PROD"),
  );
  const CALL = "scripts/ci/prod-previous-assets.sh";

  test("the deploy keeps the scripts before it stops the app, and warns if it cannot", () => {
    const at = deploy.indexOf(CALL);
    assert.ok(
      at > 0 && at < deploy.indexOf("docker stop nestjs-remix-monorepo-prod"),
    );
    assert.match(
      deploy,
      /if ! bash "\$GITHUB_WORKSPACE\/scripts\/ci\/prod-previous-assets\.sh"; then\s+echo "::warning::/,
    );
  });

  test("the rollback keeps the scripts of the version it withdraws", () => {
    const rollback = read("scripts/ci/prod-rollback.sh");
    const at = rollback.indexOf(
      'bash "$SCRIPT_DIR/prod-previous-assets.sh" ||',
    );
    assert.ok(at > 0 && at < rollback.indexOf('docker stop "$CONTAINER"'));
  });

  test("the app mounts the kept directory read-only", () => {
    assert.match(
      read("docker-compose.prod.yml"),
      /- \.\/previous-assets:\/app\/previous-assets:ro\n/,
    );
  });

  test("Caddy: a missing script is never stored, a present one keeps its cache", () => {
    const caddy = read("config/caddy/Caddyfile");
    const block =
      /@assets path \/assets\/\*\n[\s\S]*?\n    \}\n/.exec(caddy)?.[0] ?? "";
    assert.match(block, /header Cache-Control "public, max-age=86400"/);
    assert.match(
      block,
      /@asset_error status 4xx 5xx\s+handle_response @asset_error \{\s+header >Cache-Control "no-store"\s+copy_response\s+\}/,
    );
    assert.ok(caddy.indexOf("@assets path") < caddy.indexOf("@static path"));
  });

  test("this proof runs before any PROD mutation", () => {
    const verify = release.indexOf(
      "node --test scripts/ci/prod-previous-assets.test.mjs",
    );
    assert.ok(
      verify > 0 && verify < release.indexOf("- name: Login to Docker Hub"),
    );
  });
});
