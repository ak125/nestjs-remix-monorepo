// Calcul en mémoire sur les observations du dossier. Aucun accès réseau ou fichier.
const day = 86400000;
const compare = (a, b) => (a > b) - (a < b);
function time(value) {
  if (typeof value !== "string" || !/^\d{4}-\d\d-\d\d(?:T.+Z)?$/.test(value))
    return NaN;
  const t = Date.parse(value);
  return Number.isFinite(t) &&
    new Date(t).toISOString().slice(0, 10) === value.slice(0, 10)
    ? t
    : NaN;
}
function youtube(raw) {
  const u = new URL(raw);
  const host = u.hostname.replace(/^(www|m)\./, "");
  const id =
    host === "youtu.be"
      ? u.pathname.slice(1)
      : host === "youtube.com" &&
        (u.pathname === "/watch"
          ? u.searchParams.get("v")
          : u.pathname.match(/^\/(?:shorts|embed)\/([\w-]+)$/)?.[1]);
  if (!/^https?:$/.test(u.protocol) || !id || !/^[\w-]{11}$/.test(id))
    throw Error("URL YouTube");
  return id;
}
// Vue de lecture seulement. Les originaux restent dans le dossier, même en cas d’écart.
export function lecture(row) {
  const {
    url,
    source_url,
    observed_at,
    discovered_at,
    duration_s,
    duration_sec,
  } = row;
  const id = youtube(url ?? source_url);
  if (
    (source_url != null && id !== youtube(source_url)) ||
    (duration_s != null &&
      duration_sec != null &&
      duration_s !== duration_sec) ||
    (observed_at != null &&
      discovered_at != null &&
      observed_at !== discovered_at)
  )
    throw Error("alias divergents");
  return {
    id,
    url: "https://www.youtube.com/watch?v=" + id,
    observed_at: observed_at ?? null,
    duration_s: duration_s ?? duration_sec ?? null,
  };
}

// Rapport à la médiane des autres originaux de la chaîne, au même âge. `vues` exclut la
// candidate. Un vrai zéro compte, une vue inconnue ne compte pas. Rien sous `minimum`.
export function surperformance(candidate, vues, minimum = 5) {
  if (!Number.isInteger(minimum) || minimum < 3) throw Error("effectif");
  const known = [candidate, ...vues].filter((v) => v != null);
  if (known.some((v) => !Number.isSafeInteger(v) || v < 0))
    throw Error("compteur");
  const peers = vues.filter((v) => v != null).sort((a, b) => a - b);
  const n = peers.length;
  const median =
    n >= minimum
      ? (peers[Math.floor((n - 1) / 2)] + peers[Math.floor(n / 2)]) / 2
      : null;
  return {
    n,
    median,
    ratio: median > 0 && candidate != null ? candidate / median : null,
  };
}

// Une exécution par question, marché et date de comparaison. Les valeurs de vues
// sont celles du relevé, jamais des estimations à partir de l’âge.
export function classer(rows, date) {
  const end = time(date);
  if (!Number.isFinite(end)) throw Error("date");
  const ids = new Map(),
    ecarts = [];
  for (const row of rows) {
    try {
      const { id, observed_at } = lecture(row);
      const {
        question,
        format,
        lang,
        channel,
        origin = id,
        published,
        counter,
        views,
      } = row;
      if (!question || !lang || !format || !origin)
        throw Error("groupe incomplet");
      if (
        new URL(row.url ?? row.source_url).pathname.startsWith("/shorts/") &&
        format !== "short"
      )
        throw Error("format Short contradictoire");
      const t = time(observed_at);
      if (!Number.isFinite(t) || t > end || !counter)
        throw Error("relevé non daté ou hors période");
      if (views != null && (!Number.isSafeInteger(views) || views < 0))
        throw Error("compteur");
      const first = time(published);
      if (first > t) throw Error("publication");
      const period = !Number.isFinite(first)
        ? "?"
        : end - first > 365 * day
          ? "ancien"
          : "récent";
      const group = JSON.stringify([question, "youtube", format, lang, period]);
      const reason =
        row.reason || (row.relevant === true ? null : "pertinence non établie");
      const meta = JSON.stringify([group, origin, channel, published, reason]);
      if (!ids.has(id))
        ids.set(id, {
          id,
          group,
          origin,
          channel,
          first,
          meta,
          reason,
          history: new Map(),
        });
      const item = ids.get(id);
      const value = { t, views: views ?? null, counter };
      if (
        item.meta !== meta ||
        (item.history.has(t) &&
          JSON.stringify(item.history.get(t)) !== JSON.stringify(value))
      )
        item.conflict = true;
      item.history.set(t, value);
    } catch (e) {
      ecarts.push([row.url ?? row.source_url ?? "", e.message]);
    }
  }
  const result = [];
  for (const item of ids.values()) {
    const { id, group, origin, channel, first, reason, conflict } = item;
    if (conflict || reason || origin !== id) {
      ecarts.push([
        id,
        conflict
          ? "observations incompatibles"
          : reason || "reprise de " + origin,
      ]);
      continue;
    }
    const history = [...item.history.values()].sort((a, b) => a.t - b.t);
    const a = history.at(-2),
      b = history.at(-1);
    const growth =
      a &&
      a.counter === b.counter &&
      a.views != null &&
      b.views != null &&
      b.views >= a.views
        ? ((b.views - a.views) * day) / (b.t - a.t)
        : null;
    result.push({
      id,
      group: JSON.stringify([...JSON.parse(group), b.counter]),
      channel,
      history,
      views: b.views,
      counter: b.counter,
      age: Number.isFinite(first) ? (b.t - first) / day : null,
      growth,
    });
  }
  result.sort(
    (a, b) =>
      compare(a.group, b.group) ||
      (b.views ?? -1) - (a.views ?? -1) ||
      compare(a.id, b.id),
  );
  const ranks = new Map();
  for (const v of result) {
    v.rank = v.views == null ? null : (ranks.get(v.group) ?? 0) + 1;
    if (v.rank) ranks.set(v.group, v.rank);
    const peers = result
      .filter(
        (p) =>
          p !== v &&
          v.channel &&
          p.channel === v.channel &&
          p.group === v.group &&
          p.counter === v.counter &&
          v.age > 0 &&
          p.age != null &&
          Math.abs(p.age - v.age) <= v.age * 0.1 &&
          p.views != null,
      )
      .map((p) => p.views);
    Object.assign(v, surperformance(v.views, peers));
  }
  return {
    result,
    ecarts: [
      ...new Map(ecarts.map((e) => [JSON.stringify(e), e])).values(),
    ].sort((a, b) => compare(JSON.stringify(a), JSON.stringify(b))),
  };
}
