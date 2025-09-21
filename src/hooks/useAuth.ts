import { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import type { User } from '@supabase/supabase-js';

export interface StaffUser {
  id: string;
  staff_id: string;
  name: string;
  role: 'admin' | 'teacher' | 'security';
  email: string;
  phone: string | null;
  department: string | null;
}

export function useAuth() {
  const [user, setUser] = useState<User | null>(null);
  const [staff, setStaff] = useState<StaffUser | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Get initial session
    supabase.auth.getSession().then(({ data: { session } }) => {
      setUser(session?.user ?? null);
      if (session?.user) {
        fetchStaffInfo(session.user.email!);
      } else {
        setLoading(false);
      }
    });

    // Listen for auth changes
    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user ?? null);
      if (session?.user) {
        fetchStaffInfo(session.user.email!);
      } else {
        setStaff(null);
        setLoading(false);
      }
    });

    return () => subscription.unsubscribe();
  }, []);

  const fetchStaffInfo = async (email: string) => {
    try {
      const { data, error } = await supabase
        .from('staff')
        .select('*')
        .eq('email', email)
        .single();

      if (error) {
        console.error('Error fetching staff info:', error);
        setStaff(null);
      } else {
        setStaff(data);
      }
    } catch (error) {
      console.error('Error fetching staff info:', error);
      setStaff(null);
    } finally {
      setLoading(false);
    }
  };

  const signIn = async (email: string, password: string) => {
    const { data, error } = await supabase.auth.signInWithPassword({
      email,
      password,
    });
    return { data, error };
  };

  const signUp = async (email: string, password: string) => {
    const { data, error } = await supabase.auth.signUp({
      email,
      password,
    });
    return { data, error };
  };

  const signOut = async () => {
    const { error } = await supabase.auth.signOut();
    return { error };
  };

  return {
    user,
    staff,
    loading,
    signIn,
    signUp,
    signOut,
  };
}