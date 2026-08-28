import React, { createContext, useContext, useState, useEffect } from 'react';
import { supabase } from '../lib/supabase';
import type { Profile } from '../types';

interface AuthContextType {
  user: Profile | null;
  loading: boolean;
  loginColaborador: (email: string, pass: string) => Promise<{ ok: boolean; error?: string }>;
  loginAdmin: (email: string, pass: string) => Promise<{ ok: boolean; error?: string }>;
  logout: () => Promise<void>;
  refreshProfile: () => Promise<void>;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [user, setUser] = useState<Profile | null>(null);
  const [loading, setLoading] = useState<boolean>(true);

  const fetchProfile = async (userId: string) => {
    try {
      const { data, error } = await supabase
        .from('profiles')
        .select('*')
        .eq('id', userId)
        .single();

      if (error) throw error;
      setUser(data);
    } catch (e) {
      console.error('Error fetching user profile:', e);
      setUser(null);
    }
  };

  const refreshProfile = async () => {
    if (user?.id) {
      await fetchProfile(user.id);
    }
  };

  useEffect(() => {
    // Check active session
    supabase.auth.getSession().then(({ data: { session } }) => {
      if (session?.user) {
        fetchProfile(session.user.id).finally(() => setLoading(false));
      } else {
        setLoading(false);
      }
    });

    // Listen for auth changes
    const { data: { subscription } } = supabase.auth.onAuthStateChange(
      async (_event, session) => {
        if (session?.user) {
          await fetchProfile(session.user.id);
        } else {
          setUser(null);
        }
        setLoading(false);
      }
    );

    return () => {
      subscription.unsubscribe();
    };
  }, []);

  const loginColaborador = async (email: string, pass: string): Promise<{ ok: boolean; error?: string }> => {
    try {
      if (!email.trim() || !pass) {
        return { ok: false, error: 'E-mail e senha são obrigatórios.' };
      }

      const { data, error } = await supabase.auth.signInWithPassword({
        email: email.trim(),
        password: pass,
      });

      if (error) {
        return { ok: false, error: 'Senha incorreta ou erro de autenticação.' };
      }

      // Validar se o perfil realmente é colaborador e não está bloqueado
      const { data: profile, error: pError } = await supabase
        .from('profiles')
        .select('role, blocked')
        .eq('id', data.user.id)
        .single();

      if (pError || !profile) {
        await supabase.auth.signOut();
        return { ok: false, error: 'Erro ao verificar o perfil do colaborador.' };
      }

      if (profile.blocked) {
        await supabase.auth.signOut();
        return { ok: false, error: 'Acesso bloqueado por excesso de tentativas. Entre em contato com seu supervisor para liberar seu acesso.' };
      }

      if (profile.role !== 'colaborador') {
        await supabase.auth.signOut();
        return { ok: false, error: 'Acesso negado. Esta conta não possui privilégios de colaborador.' };
      }

      return { ok: true };
    } catch (e: any) {
      console.error(e);
      return { ok: false, error: e.message || 'Erro inesperado ao conectar.' };
    }
  };

  const loginAdmin = async (email: string, pass: string): Promise<{ ok: boolean; error?: string }> => {
    try {
      if (!email.trim() || !pass) {
        return { ok: false, error: 'E-mail e senha são obrigatórios.' };
      }

      const { data, error } = await supabase.auth.signInWithPassword({
        email: email.trim(),
        password: pass,
      });

      if (error) {
        return { ok: false, error: 'Credenciais incorretas ou acesso negado.' };
      }

      // Validar se o perfil realmente é admin
      const { data: profile, error: pError } = await supabase
        .from('profiles')
        .select('role')
        .eq('id', data.user.id)
        .single();

      if (pError || !profile || profile.role !== 'admin') {
        await supabase.auth.signOut();
        return { ok: false, error: 'Acesso negado. Esta conta não possui privilégios de administrador.' };
      }

      return { ok: true };
    } catch (e: any) {
      console.error(e);
      return { ok: false, error: e.message || 'Erro de conexão.' };
    }
  };

  const logout = async () => {
    await supabase.auth.signOut();
    setUser(null);
  };

  return (
    <AuthContext.Provider
      value={{ user, loading, loginColaborador, loginAdmin, logout, refreshProfile }}
    >
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
};
