#!/usr/bin/env node

const fs = require("fs");
const path = require("path");

const [input, output] = process.argv.slice(2);

if (!input || !output) {
  console.error("Usage: render-template.js <input> <output>");
  process.exit(2);
}

function valueFor(mode, name) {
  const value = process.env[name];
  if (value === undefined) {
    throw new Error(`Missing template environment variable: ${name}`);
  }

  if (mode === "json") {
    return JSON.stringify(value);
  }

  if (mode === "csvJsonArray") {
    const values = value
      .split(/[,\s]+/)
      .map((item) => item.trim())
      .filter(Boolean);
    return JSON.stringify(values, null, 6);
  }

  return value;
}

const template = fs.readFileSync(input, "utf8");
const rendered = template.replace(
  /\{\{\s*(?:(raw|json|csvJsonArray):)?([A-Z0-9_]+)\s*\}\}/g,
  (_match, mode = "raw", name) => valueFor(mode, name)
);

fs.mkdirSync(path.dirname(output), { recursive: true });
fs.writeFileSync(output, rendered, "utf8");
