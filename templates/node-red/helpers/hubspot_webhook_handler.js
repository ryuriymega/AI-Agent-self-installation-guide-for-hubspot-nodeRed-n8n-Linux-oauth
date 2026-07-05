#!/usr/bin/env node

const fs = require("fs");
const path = require("path");

const DEFAULT_WEBHOOK_LOG = "/root/.node-red/hubspot-webhooks.jsonl";

function argValue(name) {
  const index = process.argv.indexOf(name);
  if (index === -1 || index === process.argv.length - 1) {
    return undefined;
  }
  return process.argv[index + 1];
}

function readPayload() {
  const payloadB64 = argValue("--payload-b64");
  if (!payloadB64) {
    return [];
  }
  const decoded = Buffer.from(payloadB64, "base64").toString("utf8");
  return JSON.parse(decoded);
}

function appendJsonLine(file, record) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.appendFileSync(file, `${JSON.stringify(record)}\n`, { encoding: "utf8", mode: 0o600 });
  fs.chmodSync(file, 0o600);
}

function main() {
  const payload = readPayload();
  const events = Array.isArray(payload) ? payload : [payload];
  const file = process.env.HUBSPOT_WEBHOOK_LOG || DEFAULT_WEBHOOK_LOG;
  const now = new Date().toISOString();

  for (const event of events) {
    appendJsonLine(file, {
      receivedAt: now,
      event,
    });
  }

  console.log(
    JSON.stringify({
      ok: true,
      action: "webhook",
      count: events.length,
      logFile: file,
    })
  );
}

try {
  main();
} catch (error) {
  console.error(JSON.stringify({ ok: false, error: error.message }));
  process.exit(1);
}
