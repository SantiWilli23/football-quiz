import React from "react";
import ReactDOM from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import App from "./App.jsx";
import { loadFutotal2 } from "./v2/useFutotal2.js";
import ScoreCelebration from "./components/ScoreCelebration.jsx";
import { AuthProvider } from "./context/AuthContext.jsx";
import { GroupProvider } from "./context/GroupContext.jsx";
import { ThemeProvider } from "./context/ThemeContext.jsx";
import { ToastProvider } from "./context/ToastContext.jsx";
import { applyStoredDensity } from "./utils/density.js";
import { applyDevice, watchDevice } from "./utils/device.js";
import DeviceShell from "./components/DeviceShell.jsx";
import "./index.css";
import "./v2/v2.css";
import { polyfillCountryFlagEmojis } from "country-flag-emoji-polyfill";
import flagFontUrl from "country-flag-emoji-polyfill/dist/TwemojiCountryFlags.woff2?url";

// Después de un despliegue, una pestaña vieja puede pedir un archivo que ya no existe: se recarga
// una vez para tomar la versión nueva (la marca evita recargar sin fin si no hay señal).
window.addEventListener("vite:preloadError", (event) => {
  try {
    if (Date.now() - Number(sessionStorage.getItem("fq_reload") || 0) < 60_000) return;
    sessionStorage.setItem("fq_reload", String(Date.now()));
  } catch {
    return;
  }
  event.preventDefault();
  window.location.reload();
});

// Se adelanta lo que la portada va a pedir igual, para no encadenar un viaje detrás de otro: las
// funciones activas y, con sesión iniciada en «/» o «/hoy», el código de «Hoy» (a la par de /auth/me).
loadFutotal2();
try {
  if (localStorage.getItem("fq_token") && ["/", "/hoy"].includes(window.location.pathname)) {
    import("./v2/Hoy.jsx").catch(() => {});
  }
} catch { /* sin storage */ }

applyStoredDensity();
applyDevice();
watchDevice();

// Windows no trae banderas emoji (muestra "AR", "NL"...): si el navegador no
// las dibuja, se carga una fuente solo con banderas (servida desde la app).
polyfillCountryFlagEmojis("Twemoji Country Flags", flagFontUrl);

// Registrar el service worker de una vez (no solo cuando el usuario activa
// push, como era antes) para que la PWA sea instalable y funcione el modo
// offline básico desde la primera visita.
if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("/sw.js").catch(() => {
      /* si falla, la app sigue funcionando normal sin PWA */
    });
  });
}

ReactDOM.createRoot(document.getElementById("root")).render(
  <React.StrictMode>
    <DeviceShell>
    <ThemeProvider>
      <BrowserRouter>
        <AuthProvider>
          <GroupProvider>
            <ToastProvider>
              <App />
              <ScoreCelebration />
            </ToastProvider>
          </GroupProvider>
        </AuthProvider>
      </BrowserRouter>
    </ThemeProvider>
    </DeviceShell>
  </React.StrictMode>
);
