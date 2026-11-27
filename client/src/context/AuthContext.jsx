import { createContext, useCallback, useContext, useEffect, useState } from "react";
import api from "../api.js";

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);
  const [offline, setOffline] = useState(false);

  const refreshMe = useCallback(async () => {
    const token = localStorage.getItem("fq_token");
    if (!token) {
      setUser(null);
      setStats(null);
      setLoading(false);
      return;
    }
    try {
      const { data } = await api.get("/auth/me");
      setUser(data.user);
      setStats(data.stats);
      setOffline(false);
    } catch (err) {
      // Solo se cierra la sesión si el servidor rechaza la cuenta. Sin señal o con el
      // servidor arrancando se conserva el token (y lo que ya estaba cargado).
      if ([401, 403, 404].includes(err?.response?.status)) {
        localStorage.removeItem("fq_token");
        setUser(null);
        setStats(null);
      } else {
        setOffline(true);
      }
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    refreshMe();
  }, [refreshMe]);

  // Si llegaste por un link de invitación (/invitacion/:code) y te tuviste
  // que registrar antes de poder unirte, el código quedó guardado — apenas
  // hay sesión, se une solo, sin que el usuario tenga que volver a tipearlo.
  const joinPendingInviteIfAny = async () => {
    const pending = localStorage.getItem("fq_pending_invite");
    if (!pending) return;
    localStorage.removeItem("fq_pending_invite");
    try {
      await api.post("/groups/join", { invite_code: pending });
    } catch {
      /* si ya era miembro o el código venció, no rompe el login/registro */
    }
  };

  const login = async (email, password) => {
    const { data } = await api.post("/auth/login", { email, password });
    localStorage.setItem("fq_token", data.token);
    setUser(data.user);
    await joinPendingInviteIfAny();
    await refreshMe();
  };

  const register = async (username, email, password) => {
    const { data } = await api.post("/auth/register", { username, email, password });
    localStorage.setItem("fq_token", data.token);
    setUser(data.user);
    await joinPendingInviteIfAny();
    await refreshMe();
    return data; // trae el código de recuperación, que se muestra una sola vez
  };

  const logout = () => {
    localStorage.removeItem("fq_token");
    setUser(null);
    setStats(null);
  };

  return (
    <AuthContext.Provider value={{ user, stats, loading, offline, login, register, logout, refreshMe }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  return useContext(AuthContext);
}
