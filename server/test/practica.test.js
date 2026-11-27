import { test, after } from "node:test";
import assert from "node:assert/strict";
import { useTempDatabase } from "./helpers.js";

const cleanup = useTempDatabase();
const { db, initSchema } = await import("../db/client.js");
const { default: router } = await import("../routes/public.js");
after(() => cleanup());

const handler = router.stack.find((l) => l.route?.path === "/practice").route.stack.at(-1).handle;
const get = () => new Promise((resolve) => handler({}, { status() { return this; }, json: resolve }));

test("la práctica del día se arma una vez y después sale de la memoria", async () => {
  await initSchema();
  const [a, b] = await Promise.all([get(), get()]);
  assert.deepEqual(a, b);
  const { execute } = db;
  let queries = 0;
  db.execute = (...x) => { queries += 1; return execute.apply(db, x); };
  try {
    assert.deepEqual(await get(), a);
  } finally {
    db.execute = execute;
  }
  assert.equal(queries, 0);
});
