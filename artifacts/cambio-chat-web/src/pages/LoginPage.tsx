import { useState } from "react";
import { useAuth } from "@/hooks/useAuth";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import * as z from "zod/v4";
import { Eye, EyeOff, LogIn } from "lucide-react";
import { motion } from "framer-motion";
import { cn } from "@/lib/utils";

const loginSchema = z.object({
  username: z.string().min(3, "Usuário deve ter pelo menos 3 caracteres"),
  password: z.string().min(4, "Senha deve ter pelo menos 4 caracteres"),
});

type LoginForm = z.infer<typeof loginSchema>;

const users: Record<string, { password: string; user: any }> = {
  "operador1": { password: "1234", user: { id: "1", name: "Operador 1", role: "operador" } },
  "supervisor": { password: "1234", user: { id: "2", name: "Supervisor", role: "supervisor" } },
  "admin": { password: "1234", user: { id: "3", name: "Administrador", role: "admin" } },
};

export default function LoginPage() {
  const { login } = useAuth();
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<LoginForm>({
    resolver: zodResolver(loginSchema),
  });

  const onSubmit = async (data: LoginForm) => {
    setError(null);
    const creds = users[data.username];
    if (!creds || creds.password !== data.password) {
      setError("Usuário ou senha inválidos");
      return;
    }
    // Simulated token - in production would come from API
    const token = btoa(JSON.stringify({ user: creds.user }));
    login(creds.user, token);
  };

  return (
    <div className="min-h-screen flex items-center justify-center p-4">
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        className="w-full max-w-md glass-strong rounded-2xl p-8 border border-white/10"
      >
        <div className="text-center mb-8">
          <div className="w-16 h-16 mx-auto mb-4 rounded-xl bg-crimson-gradient flex items-center justify-center shadow-lg">
            <span className="text-white font-bold text-2xl">FX</span>
          </div>
          <h1 className="text-2xl font-bold text-white">Finance Desk Pro</h1>
          <p className="text-gray-400 mt-2">Câmbio Operacional</p>
        </div>

        <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
          <div>
            <label className="block text-sm font-medium text-gray-300 mb-2">
              Usuário
            </label>
            <input
              {...register("username")}
              type="text"
              className={cn(
                "w-full px-4 py-3 rounded-lg bg-black/30 border border-white/20 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-crimson-500 focus:border-transparent transition-all",
                errors.username && "border-red-500"
              )}
              placeholder="operador1 / supervisor / admin"
            />
            {errors.username && (
              <p className="mt-1 text-sm text-red-400">{errors.username.message}</p>
            )}
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-300 mb-2">
              Senha
            </label>
            <div className="relative">
              <input
                {...register("password")}
                type={showPassword ? "text" : "password"}
                className={cn(
                  "w-full px-4 py-3 rounded-lg bg-black/30 border border-white/20 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-crimson-500 focus:border-transparent transition-all",
                  errors.password && "border-red-500"
                )}
                placeholder="••••••••"
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-white"
              >
                {showPassword ? <EyeOff className="w-5 h-5" /> : <Eye className="w-5 h-5" />}
              </button>
            </div>
            {errors.password && (
              <p className="mt-1 text-sm text-red-400">{errors.password.message}</p>
            )}
          </div>

          {error && (
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              className="p-3 rounded-lg bg-red-500/20 border border-red-500/50 text-red-300 text-sm"
            >
              {error}
            </motion.div>
          )}

          <button
            type="submit"
            disabled={isSubmitting}
            className="w-full py-3 px-4 bg-crimson-gradient hover:from-crimson-600 hover:to-crimson-800 text-white font-semibold rounded-lg shadow-lg shadow-crimson-500/25 transition-all disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center gap-2"
          >
            <LogIn className="w-4 h-4" />
            {isSubmitting ? "Entrando..." : "Entrar"}
          </button>
        </form>

        <div className="mt-6 pt-6 border-t border-white/10 text-xs text-gray-500">
          <p className="text-center">
            Demo: operador1 / supervisor / admin • senha: 1234
          </p>
        </div>
      </motion.div>
    </div>
  );
}