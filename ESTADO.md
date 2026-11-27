<!-- estado-proyecto -->
# Futotal: rama juego-rapido
- Pedido: que el juego arranque y cargue rápido (plan de 6 puntos).
- Hecho: seed con huella (app_meta), lotes y sin Trivia/Modo B; service worker v2; caché de estáticos; partido, práctica y copa en memoria; portada sin espera.
- Queda: unir a main y desplegar (sin push todavía). Probado en navegador local; no contra Turso ni Render.
- Arreglo extra: sin señal ya no cierra la sesión; muestra Reintentar.
- Siguiente: tras desplegar, mirar en los logs de Render cuánto tarda el arranque.
- Verificar: npm test en server/ y npm run build en client/.
- Ojo: pruebas intermitentes por azar en draft.test.js y onboarding.test.js (Javier Hernández).
