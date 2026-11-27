import { test, after } from "node:test";
import assert from "node:assert/strict";
import { useTempDatabase } from "./helpers.js";

const cleanup = useTempDatabase();
process.env.FUTOTAL2 = "1";
const { db } = await import("../db/client.js");
const { prepareDatabase } = await import("../db/seed.js");
after(() => cleanup());

const count = async (sql) => Number((await db.execute(sql)).rows[0].n);

test("el seed sin cambios hace como mucho 2 consultas", async () => {
  assert.equal((await prepareDatabase()).seeded, true);
  assert.ok((await count("SELECT COUNT(*) AS n FROM duel_questions")) > 0);
  assert.ok((await count("SELECT COUNT(*) AS n FROM ej_players")) > 0);
  assert.equal(await count("SELECT COUNT(*) AS n FROM questions"), 0, "con el rediseño no se genera Trivia");
  assert.equal(await count("SELECT COUNT(*) AS n FROM special_questions"), 0);

  let queries = 0;
  const { execute, batch } = db;
  db.execute = (...a) => { queries += 1; return execute.apply(db, a); };
  db.batch = (...a) => { queries += 1; return batch.apply(db, a); };
  try {
    assert.equal((await prepareDatabase()).seeded, false);
  } finally {
    db.execute = execute;
    db.batch = batch;
  }
  assert.ok(queries <= 2, `hizo ${queries} consultas`);
});

test("si cambia la huella guardada se vuelve a sembrar", async () => {
  await db.execute("UPDATE app_meta SET value = 'vieja' WHERE key = 'seed_hash'");
  assert.equal((await prepareDatabase()).seeded, true);
});

test("sin el rediseño se sigue programando la Trivia", async () => {
  process.env.FUTOTAL2 = "0";
  try {
    assert.equal((await prepareDatabase()).seeded, true);
    assert.equal(await count("SELECT COUNT(*) AS n FROM questions"), 240);
    assert.equal((await prepareDatabase()).seeded, false);
  } finally {
    process.env.FUTOTAL2 = "1";
  }
});
