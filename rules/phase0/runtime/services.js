import { within } from './interactions';
import { snapshot } from './data';
import {
  scope,
  dom,
  documentFor,
  emit,
  network,
  hostCall,
  request,
  enableNetwork,
  bindingForScope,
} from './transport';
let config = {},
  installed = false;
export function configureRuntime(c) {
  installed = !!c.installed;
  if (installed) enableNetwork(c.measure);
  if (config.image?.headers)
    emit('imageDefaults', { headers: headers(config.image.headers) });
}
export const Node = Object.freeze({
  ELEMENT_NODE: 1,
  ATTRIBUTE_NODE: 2,
  TEXT_NODE: 3,
});
const parser = (format) => ({
  parse: (text, options) =>
    documentFor(scope()[0], text, options?.baseURL, format),
});
export const html = parser('html'),
  xml = parser('xml');
export const json = {
  query: (data, path) => dom('json', 0, snapshot(data, 'json.query'), path),
};
export function defineMirror(bases) {
  const mirrors = Object.freeze([...new Set(bases)]);
  return Object.freeze({ url: (path) => Object.freeze({ mirrors, path }) });
}
export function join(url, base = config.baseURL) {
  return typeof url === 'string' ? dom('join', 0, url, base ?? '') : url;
}
function params(query) {
  return Object.keys(query ?? {})
    .filter((k) => query[k] !== undefined)
    .sort()
    .map((k) => encodeURIComponent(k) + '=' + encodeURIComponent(query[k]))
    .join('&');
}
function append(path, query) {
  const raw = path.split('#')[0];
  return query ? raw + (raw.includes('?') ? '&' : '?') + query : raw;
}
function headers(...groups) {
  const out = Object.create(null);
  for (const group of groups)
    for (const [k, v] of Object.entries(group ?? {})) {
      if (/^(host|cookie2?|set-cookie2?)$/i.test(k))
        throw TypeError('forbidden header');
      out[k.toLowerCase()] = v;
    }
  return out;
}
export async function send(
  options,
  kind = 'manual',
  binding = bindingForScope(),
) {
  let req = {
    ...options,
    method: options.method ?? 'GET',
    headers: headers(config.headers, options.headers),
    context: snapshot(options.context ?? {}, 'request.context'),
  };
  if (config.beforeRequest)
    req = await within('beforeRequest', () => config.beforeRequest(req));
  const h = headers(req.headers);
  const base = join(req.url),
    query = params(req.query);
  const url =
    typeof base === 'string'
      ? append(base, query)
      : { ...base, path: append(base.path, query) };
  if (!installed) {
    const data = await request(...binding, kind, url, req.cache);
    return { data, meta: { url, status: 200, headers: {}, cancelled: false } };
  }
  let body = req.body;
  if (
    !(body instanceof Uint8Array) &&
    body !== undefined &&
    typeof body !== 'string'
  ) {
    if (h['content-type']?.startsWith('application/x-www-form-urlencoded'))
      body = params(body);
    else {
      h['content-type'] ??= 'application/json';
      body = JSON.stringify(snapshot(body, 'request.body'));
    }
  }
  const raw = await network(
    {
      op: 'http',
      url,
      method: req.method,
      headers: h,
      body,
      timeout: req.timeout,
      cache: req.cache,
      cacheKey: req.cacheKey,
      refresh: req.refresh,
      format: req.format,
    },
    kind,
    binding,
  );
  const meta = Object.freeze({
    url: raw.url,
    status: raw.status,
    headers: Object.freeze(raw.headers),
    cancelled: false,
    requestId: raw.requestId,
    context: req.context,
  });
  if (raw.status < 200 || raw.status >= 300)
    throw Object.assign(
      Error('HTTP ' + raw.status + ' request ' + raw.requestId),
      { response: meta },
    );
  let data;
  try {
    switch (raw.format) {
      case 'html':
      case 'xml':
        data = documentFor(binding[0], raw.body, raw.url, raw.format);
        break;
      case 'json':
        data = JSON.parse(raw.body);
        break;
      case 'bytes':
        data = raw.body;
        break;
      case 'text':
        data = raw.body;
        break;
      default:
        throw TypeError('unsupported format');
    }
  } catch (e) {
    throw TypeError(
      'decode request ' + raw.requestId + ' ' + raw.format + ': ' + e,
    );
  }
  if (config.afterResponse)
    data = await within('afterResponse', () =>
      config.afterResponse(data, { ...req, response: meta }),
    );
  return { data, meta };
}
const manual = async (options) => (await send(options)).data;
export const http = {
  configure: (options) => {
    config = options;
  },
  request: manual,
  get: (url, options) => manual({ ...options, url, method: 'GET' }),
  post: (url, options) => manual({ ...options, url, method: 'POST' }),
};
export const storage = {
  set: (key, value) =>
    hostCall({ op: 'set', key, value: snapshot(value, 'storage.' + key) }),
  async get(key, fallback) {
    const data = await hostCall({ op: 'get', key });
    return Object.hasOwn(data, 'value') ? data.value : fallback;
  },
  has: (key) => hostCall({ op: 'has', key }),
  keys: () => hostCall({ op: 'keys' }),
  remove: (key) => hostCall({ op: 'remove', key }),
  clear: () => hostCall({ op: 'clear' }),
};
async function dictionary(q) {
  const result = await hostCall(q);
  if (result.unavailable) emit('dictionaryUnavailable', { name: q.key });
  return result.values;
}
export const dict = {
  async get(key, text) {
    return (await dict.getMany(key, [text]))[0];
  },
  getMany: (key, keys) => dictionary({ op: 'lookup', key, keys }),
  search: (key, text, options) =>
    dictionary({ op: 'search', key, text, options }),
};
const cookieCall = (url, line) =>
  hostCall({ op: 'cookies', url: join(url), line });
export const cookies = {
  async get(name, url) {
    return (await cookieCall(url)).find(([k]) => k === name)?.[1] ?? null;
  },
  async has(names, url) {
    const pairs = await cookieCall(url);
    return names.every((name) => pairs.some(([k]) => name === k));
  },
  set: (name, value, url, path = '/') =>
    cookieCall(url, name + '=' + value + '; Path=' + path),
  remove: (name, url, path = '/') =>
    cookieCall(url, name + '=; Max-Age=0; Path=' + path),
};
