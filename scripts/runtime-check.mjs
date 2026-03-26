import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import net from "node:net";

const repoRoot = resolve(import.meta.dirname, "..");
const envPaths = [resolve(repoRoot, ".env"), resolve(repoRoot, ".env.local")];
const loadedEnvFiles = [];

for (const filePath of envPaths) {
  if (!existsSync(filePath)) {
    continue;
  }

  loadedEnvFiles.push(filePath);
  const content = readFileSync(filePath, "utf8");

  for (const line of content.split(/\r?\n/)) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith("#")) {
      continue;
    }

    const separatorIndex = trimmed.indexOf("=");
    if (separatorIndex <= 0) {
      continue;
    }

    const key = trimmed.slice(0, separatorIndex).trim();
    if (!key || process.env[key] !== undefined) {
      continue;
    }

    let value = trimmed.slice(separatorIndex + 1).trim();
    if (
      (value.startsWith("\"") && value.endsWith("\"")) ||
      (value.startsWith("'") && value.endsWith("'"))
    ) {
      value = value.slice(1, -1);
    }

    process.env[key] = value;
  }
}

const requiredEnvKeys = [
  "DATABASE_URL",
  "REDIS_URL",
  "API_PORT",
  "API_HOST",
  "WEB_PORT",
  "WEB_HOST"
];
const missingEnvKeys = requiredEnvKeys.filter((key) => !process.env[key]);
const warnings = [];
const configFailures = [];
const unreachableServices = [];

if (loadedEnvFiles.length === 0) {
  configFailures.push("No .env or .env.local file was found at the repo root.");
}

if (missingEnvKeys.length > 0) {
  configFailures.push(`Missing required env keys: ${missingEnvKeys.join(", ")}`);
}

const nodeMajor = Number(process.versions.node.split(".")[0] ?? "0");
if (!Number.isFinite(nodeMajor) || nodeMajor < 22) {
  configFailures.push(`Node.js 22+ is required. Current version: ${process.versions.node}`);
}

if (!process.env.SURVEY_ACCESS_TOKEN_SECRET || process.env.SURVEY_ACCESS_TOKEN_SECRET === "replace-me") {
  warnings.push("SURVEY_ACCESS_TOKEN_SECRET is unset or using the placeholder value.");
}

const checks = [];

if (process.env.DATABASE_URL) {
  const dbTarget = toHostPort(process.env.DATABASE_URL, 5432);
  checks.push({
    label: `PostgreSQL (${dbTarget.host}:${dbTarget.port})`,
    ...dbTarget
  });
}

if (process.env.REDIS_URL) {
  const redisTarget = toHostPort(process.env.REDIS_URL, 6379);
  checks.push({
    label: `Redis (${redisTarget.host}:${redisTarget.port})`,
    ...redisTarget
  });
}

const connectivityResults = await Promise.all(
  checks.map(async (check) => {
    const reachable = await canConnect(check.host, check.port, 1200);

    if (!reachable) {
      unreachableServices.push(check.label);
    }

    return {
      label: check.label,
      reachable
    };
  })
);

console.log("Runtime preflight");
console.log(`Repo root: ${repoRoot}`);
console.log(`Loaded env files: ${loadedEnvFiles.length > 0 ? loadedEnvFiles.join(", ") : "(none)"}`);
console.log(`Node.js: ${process.versions.node}`);

for (const result of connectivityResults) {
  console.log(`${result.reachable ? "[ok]" : "[fail]"} ${result.label}`);
}

for (const warning of warnings) {
  console.log(`[warn] ${warning}`);
}

if (configFailures.length > 0 || unreachableServices.length > 0) {
  for (const failure of configFailures) {
    console.log(`[fail] ${failure}`);
  }

  if (unreachableServices.length > 0) {
    console.log(`[fail] Unreachable services: ${unreachableServices.join(", ")}`);
  }

  console.log("Preflight failed.");
  process.exit(1);
}

console.log("Preflight passed.");

function toHostPort(rawUrl, defaultPort) {
  try {
    const url = new URL(rawUrl);

    return {
      host: url.hostname || "127.0.0.1",
      port: Number(url.port || defaultPort)
    };
  } catch {
    return {
      host: "127.0.0.1",
      port: defaultPort
    };
  }
}

function canConnect(host, port, timeoutMs) {
  return new Promise((resolvePromise) => {
    const socket = net.createConnection({ host, port });

    const cleanup = (result) => {
      socket.removeAllListeners();
      socket.destroy();
      resolvePromise(result);
    };

    socket.setTimeout(timeoutMs);
    socket.once("connect", () => cleanup(true));
    socket.once("timeout", () => cleanup(false));
    socket.once("error", () => cleanup(false));
  });
}
