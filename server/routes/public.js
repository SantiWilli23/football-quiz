import { Router } from "express";
import { rateLimit } from "../middleware/rateLimit.js";
import { enabledGames, redesignOn } from "../utils/clubs.js";
import { todayStr } from "../utils/points.js";
import { rng, dailySeed } from "../utils/futgames.js";
import { masMenosItems, penalItems, quienItems } from "../utils/daily-match.js";

// Rutas sin sesión (Futotal 2.0): la portada se juega antes de registrarse.
const router = Router();
const limiter = rateLimit({ windowMs: 60_000, max: 40 });

// El cliente pregunta si el rediseño está encendido (también sin iniciar sesión).
router.get("/features", (req, res) => res.json({ futotal2: redesignOn(), games: enabledGames() }));

// Partido de práctica: 6 preguntas (2 + 2 + 2) iguales para todos ese día. Se corrige en el
// teléfono y no da puntos, así que las respuestas viajan con las preguntas.
// Se arma una vez por día y queda en memoria (se guarda la promesa: los pedidos simultáneos
// comparten el mismo armado; si falla, el siguiente lo vuelve a intentar).
let practice = { date: null, items: null };
function practiceFor(date) {
  if (practice.date !== date) {
    const build = async () => {
      const rand = rng(dailySeed(date, "practica-portada"));
      return [...quienItems(rand, 2), ...masMenosItems(rand, 2), ...(await penalItems(rand, 2))];
    };
    const entry = { date, items: build() };
    entry.items.catch(() => { if (practice === entry) practice = { date: null, items: null }; });
    practice = entry;
  }
  return practice.items;
}

router.get("/practice", limiter, async (req, res) => {
  try {
    const date = todayStr();
    res.json({ date, items: await practiceFor(date) });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Error del servidor" });
  }
});

export default router;
