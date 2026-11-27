import { useEffect, useState } from "react";
import api from "../api.js";
import { useVersion } from "../demo/version.js";

// Futotal 2.0 viene encendido; el servidor lo apaga con FUTOTAL2=0. Se pregunta una sola vez. Si ya
// hay una respuesta guardada se dibuja con ella sin esperar (y se corrige si cambió); sin respuesta
// guardada se espera, así no parpadea la app vieja.
let pending = null;
let latest = null;
const cached = () => { try { return localStorage.getItem("fq_v2") !== "0"; } catch { return true; } };
function saved() {
  try {
    const on = localStorage.getItem("fq_v2");
    const games = JSON.parse(localStorage.getItem("fq_v2_games"));
    return on !== null && Array.isArray(games) ? { on: on !== "0", games } : null;
  } catch {
    return null;
  }
}

export function loadFutotal2() {
  if (!pending) {
    // Con el rediseño encendido se registra el service worker para poder abrir sin señal, y se
    // marca <html data-v2> (el aspecto nuevo). La respuesta se recuerda para el próximo arranque.
    const apply = (value) => {
      latest = value;
      document.documentElement.toggleAttribute("data-v2", value.on);
      if (value.on && "serviceWorker" in navigator) navigator.serviceWorker.register("/sw.js").catch(() => {});
      return value;
    };
    pending = api.get("/public/features").then(
      (r) => {
        const value = { on: !!r.data.futotal2, games: r.data.games || [] };
        try {
          localStorage.setItem("fq_v2", value.on ? "1" : "0");
          localStorage.setItem("fq_v2_games", JSON.stringify(value.games));
        } catch { /* sin storage */ }
        return apply(value);
      },
      // Sin señal: vale lo último conocido y no se pisa lo guardado.
      () => apply(saved() || { on: cached(), games: [] })
    );
  }
  return pending;
}

export default function useFutotal2() {
  const [state, setState] = useState(() => {
    const known = latest || saved();
    return known ? { ...known, ready: true } : { on: cached(), ready: false, games: [] };
  });
  // Futotal 1 (solo para el dueño): la app de antes, sin el rediseño.
  const f1 = useVersion().version === "f1";
  useEffect(() => { if (f1) document.documentElement.removeAttribute("data-v2"); else if (state.on) document.documentElement.setAttribute("data-v2", ""); }, [f1, state.on]);
  useEffect(() => {
    let alive = true;
    loadFutotal2().then(({ on, games }) => { if (alive) setState({ on, ready: true, games }); });
    return () => { alive = false; };
  }, []);
  return f1 ? { ...state, on: false, games: [] } : state;
}
