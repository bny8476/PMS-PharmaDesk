import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { Building2, KeyRound, User as UserIcon, Lock, Loader2, AlertCircle, Eye, EyeOff } from 'lucide-react';
import toast from 'react-hot-toast';
import { DASHBOARD_ROUTES } from '../config/roles.config';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { loginSchema } from '../schema/validations';

export default function LoginPage() {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(''); 
  const [showPassword, setShowPassword] = useState(false);

  const { login, isAuthenticated, activeRole } = useAuth();
  const navigate = useNavigate();

  const { register, handleSubmit, formState: { errors }, resetField, setValue } = useForm({
    resolver: zodResolver(loginSchema),
    defaultValues: {
      username: '',
      password: ''
    }
  });

  const fillDemoAccount = (username, password) => {
    setValue('username', username, { shouldValidate: true });
    setValue('password', password, { shouldValidate: true });
    setError('');
  };

  React.useEffect(() => {
    if (isAuthenticated && activeRole) {
      const target = DASHBOARD_ROUTES[activeRole] || '/dashboard/pharmacy';
      navigate(target, { replace: true });
    }
  }, [isAuthenticated, activeRole, navigate]);

  const onSubmit = async (data) => {
    setError('');
    setLoading(true);
    try {
      await login(data.username.trim(), data.password);
      toast.success('Successfully logged in');
      const role = localStorage.getItem('activeRole') || 'SYSTEM_ADMIN';
      const target = DASHBOARD_ROUTES[role] || '/dashboard/pharmacy';
      navigate(target, { replace: true });
    } catch (err) {
      const msg =
        err?.response?.data?.message ||
        err?.response?.data?.error ||
        err?.message ||
        'Invalid username or password. Please try again.';
      setError(msg);
      toast.error(msg);
      resetField('password');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-background flex items-center justify-center p-4">
      <div className="max-w-md w-full space-y-8 bg-white p-8 rounded-3xl border border-gray-200 shadow-2xl">

        {/* Header */}
        <div className="text-center">
          <div className="mx-auto h-20 w-20 bg-primary/10 rounded-2xl flex items-center justify-center mb-6 shadow-lg shadow-primary/20 border border-primary/20">
            <Building2 className="h-10 w-10 text-primary" />
          </div>
          <h2 className="mt-6 text-3xl font-extrabold text-gray-900 tracking-tight">
            PharmaDesk
          </h2>
          <p className="mt-2 text-sm text-gray-500 uppercase tracking-widest font-bold">
            DRHMS Integrated Platform
          </p>
        </div>

        {/* Form */}
        <form className="mt-8 space-y-4" onSubmit={handleSubmit(onSubmit)}>

          {/* Username */}
          <div className="relative">
            <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
              <UserIcon className="h-5 w-5 text-gray-400" />
            </div>
            <input
              id="username"
              type="text"
              autoComplete="username"
              className={`block w-full pl-12 pr-4 py-4 bg-gray-50 border rounded-xl text-gray-900 placeholder-gray-400 focus:ring-2 focus:ring-primary focus:border-transparent transition-all sm:text-sm ${
                errors.username ? 'border-red-400 bg-red-50' : 'border-gray-200'
              }`}
              placeholder="Username"
              {...register('username')}
            />
          </div>
          {errors.username && (
            <p className="text-red-500 text-xs font-medium pl-2">{errors.username.message}</p>
          )}

          {/* Password */}
          <div className="relative">
            <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
              <Lock className="h-5 w-5 text-gray-400" />
            </div>
            <input
              id="password"
              type={showPassword ? "text" : "password"}
              autoComplete="current-password"
              className={`block w-full pl-12 pr-12 py-4 bg-gray-50 border rounded-xl text-gray-900 placeholder-gray-400 focus:ring-2 focus:ring-primary focus:border-transparent transition-all sm:text-sm ${
                (errors.password || error) ? 'border-red-400 bg-red-50' : 'border-gray-200'
              }`}
              placeholder="Password"
              {...register('password')}
            />
            <div className="absolute inset-y-0 right-0 pr-4 flex items-center">
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="text-gray-400 hover:text-gray-600 focus:outline-none"
              >
                {showPassword ? <EyeOff className="h-5 w-5" /> : <Eye className="h-5 w-5" />}
              </button>
            </div>
          </div>
          {errors.password && (
            <p className="text-red-500 text-xs font-medium pl-2">{errors.password.message}</p>
          )}

          {/* Inline error — always visible, no dependency on toast */}
          {error && (
            <div className="flex items-start gap-2 text-red-600 bg-red-50 border border-red-200 rounded-xl px-4 py-3 text-sm font-medium">
              <AlertCircle className="h-4 w-4 flex-shrink-0 mt-0.5" />
              <span>{error}</span>
            </div>
          )}

          {/* Submit */}
          <div className="pt-2">
            <button
              type="submit"
              disabled={loading}
              className="group relative w-full flex justify-center items-center gap-2 py-4 px-4 border border-transparent text-sm font-bold rounded-xl text-white bg-primary hover:bg-blue-600 hover:shadow-xl hover:shadow-primary/30 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-primary transition-all disabled:opacity-50 disabled:cursor-not-allowed uppercase tracking-wider"
            >
              {loading ? (
                <><Loader2 className="h-5 w-5 animate-spin" /> Signing in...</>
              ) : (
                <><KeyRound className="h-5 w-5" /> Sign in to Workspace</>
              )}
            </button>
          </div>

          {/* Quick Demo Access */}
          <div className="pt-4 border-t border-gray-100">
            <p className="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-2.5 text-center">
              Quick Demo Accounts
            </p>
            <div className="grid grid-cols-3 gap-2">
              <button
                type="button"
                onClick={() => fillDemoAccount('admin_user', 'password')}
                className="px-2 py-2 text-xs font-medium text-slate-700 bg-slate-50 hover:bg-slate-100 rounded-xl border border-slate-200 transition-colors text-center"
              >
                Admin
              </button>
              <button
                type="button"
                onClick={() => fillDemoAccount('pharma_user', 'password')}
                className="px-2 py-2 text-xs font-medium text-blue-700 bg-blue-50 hover:bg-blue-100 rounded-lg border border-blue-200 transition-colors text-center"
              >
                Pharmacy
              </button>
              <button
                type="button"
                onClick={() => fillDemoAccount('billing_user', 'password')}
                className="px-2 py-2 text-xs font-medium text-amber-700 bg-amber-50 hover:bg-amber-100 rounded-lg border border-amber-200 transition-colors text-center"
              >
                Billing
              </button>
            </div>
            <p className="text-[11px] text-gray-400 text-center mt-2.5">
              Default password: <span className="font-mono font-medium text-gray-700">password</span>
            </p>
          </div>

        </form>
      </div>
    </div>
  );
}
