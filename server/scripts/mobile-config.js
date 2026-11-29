/**
 * Prints the values needed to run the Flutter client on a phone over Wi-Fi.
 *
 * No secrets are read or printed: this only inspects local network interfaces
 * and the PORT / API_SCHEME / API_HOST environment variables. API_SCHEME and
 * API_HOST describe the address clients use when a TLS proxy or tunnel fronts
 * the API; the API itself still listens on PORT.
 */
const os = require('node:os');
const path = require('node:path');

require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

const DEFAULT_PORT = 3000;
const DEFAULT_SCHEME = 'http';

function normalizeScheme(value) {
  const scheme = String(value ?? '').trim().toLowerCase();
  if (!scheme) return DEFAULT_SCHEME;
  if (scheme !== 'http' && scheme !== 'https') {
    throw new Error(`API_SCHEME must be http or https (received ${scheme})`);
  }
  return scheme;
}

function isPrivateIpv4(address) {
  const [first, second] = address.split('.').map(Number);
  return (
    first === 10 ||
    (first === 172 && second >= 16 && second <= 31) ||
    (first === 192 && second === 168)
  );
}

function isVirtualInterface(name) {
  return /virtual|vethernet|vmware|virtualbox|hyper-v|docker|wsl/i.test(name);
}

function interfaceRank(name) {
  if (isVirtualInterface(name)) return 3;
  if (/wi-?fi|wireless/i.test(name)) return 0;
  if (/ethernet/i.test(name)) return 1;
  return 2;
}

function lanAddresses(networkInterfaces = os.networkInterfaces()) {
  const found = [];
  for (const [name, interfaces] of Object.entries(networkInterfaces)) {
    for (const iface of interfaces || []) {
      // Skip loopback (127.x), link-local (169.254.x) and public addresses.
      if (iface.family !== 'IPv4' || iface.internal) continue;
      if (!isPrivateIpv4(iface.address)) continue;
      found.push({ name, address: iface.address });
    }
  }
  // Prefer a physical Wi-Fi/Ethernet adapter over Docker/Hyper-V virtual ones.
  return found.sort(
    (a, b) => interfaceRank(a.name) - interfaceRank(b.name) || a.name.localeCompare(b.name),
  );
}

/** Build the base URL clients use, from either API_HOST or the first LAN IP. */
function apiBaseUrl({ scheme, port, host, address }) {
  const value = String(host || '').trim().replace(/\/+$/, '');
  let origin;
  let suffix = '';

  if (value) {
    const withScheme = value.match(/^(https?):\/\/([^/]+)(.*)$/i);
    if (withScheme) {
      origin = `${withScheme[1].toLowerCase()}://${withScheme[2]}`;
      suffix = withScheme[3];
    } else {
      const hasPort = /:\d+$/.test(value);
      origin = `${scheme}://${value}${hasPort ? '' : `:${port}`}`;
    }
  } else {
    origin = `${scheme}://${address}:${port}`;
  }

  const base = `${origin}${suffix}`;
  return /\/api\/?$/i.test(base) ? base.replace(/\/+$/, '') : `${base}/api`;
}

function render({ port = DEFAULT_PORT, addresses = [], host = '', scheme: schemeInput = DEFAULT_SCHEME }) {
  const scheme = normalizeScheme(schemeInput);
  const lines = [
    'ClassMate — mobile connection helper',
    `API port: ${port} (set PORT in server/.env to change it)`,
    `API scheme: ${scheme} (set API_SCHEME=https when a TLS proxy fronts the API)`,
    '',
  ];

  if (host) {
    lines.push(`API host override: ${host}`);
  }

  if (!addresses.length && !host) {
    lines.push(
      'No LAN IPv4 address was found. Connect to Wi-Fi, then run this script again.',
      'For an Android emulator you can use 10.0.2.2 instead of a LAN address.',
    );
    return lines.join('\n');
  }

  const address = addresses.length ? addresses[0].address : null;
  const baseUrl = apiBaseUrl({ scheme, port, host, address });

  if (address) {
    lines.push('LAN IPv4 addresses detected (phone and PC must be on the same Wi-Fi):');
    for (const { name, address: lanAddress } of addresses) {
      lines.push(`  ${name.padEnd(16)} ${lanAddress}`);
    }
    lines.push('');
  }

  lines.push(
    'Run the Flutter client on a phone with:',
    `  flutter run -d <device-id> --dart-define=API_BASE_URL=${baseUrl}`,
    '',
    'Checking the API from the phone browser:',
    `  ${baseUrl}/health`,
  );

  if (address) {
    lines.push(
      '',
      'If you use the Web client on the phone, add its origin to CORS_ORIGIN in server/.env:',
      host
        ? '  Set CORS_ORIGIN to the Web client origin (for example https://app.example.com).'
        : `  CORS_ORIGIN=http://localhost:8080,http://127.0.0.1:8080,${scheme}://${address}:8080`,
      '',
      'Windows Firewall (run once, in an elevated PowerShell):',
      `  New-NetFirewallRule -DisplayName "ClassMate API TCP ${port}" \``,
      `    -Direction Inbound -Protocol TCP -LocalPort ${port} \``,
      '    -RemoteAddress LocalSubnet -Action Allow',
    );
  } else {
    lines.push(
      '',
      'Set CORS_ORIGIN in server/.env to the Web client origin (for example https://app.example.com).',
    );
  }

  if (baseUrl.startsWith('https://')) {
    lines.push(
      '',
      'HTTPS setup:',
      '  1. Terminate TLS at a reverse proxy (see server/README.md) and install its CA on the phone.',
      '  2. With mkcert, the CA is in the folder printed by `mkcert -CAROOT` (rootCA.pem).',
      '  3. Android: Settings > Security > Encryption & credentials > Install a certificate > CA certificate.',
      '  4. iOS: open the CA profile, then Settings > General > About > Certificate Trust Settings.',
      '  Self-signed certificates are rejected until the CA is trusted.',
    );
  } else {
    lines.push(
      '',
      'Plain HTTP is local-development only on a trusted LAN. Use API_SCHEME=https',
      'with a TLS proxy before any real deployment.',
    );
  }

  return lines.join('\n');
}

function mobileConfig() {
  return render({
    port: Number(process.env.PORT) || DEFAULT_PORT,
    addresses: lanAddresses(),
    host: process.env.API_HOST || '',
    scheme: process.env.API_SCHEME || DEFAULT_SCHEME,
  });
}

module.exports = { lanAddresses, apiBaseUrl, normalizeScheme, render, mobileConfig };

if (require.main === module) {
  console.log(mobileConfig());
}
