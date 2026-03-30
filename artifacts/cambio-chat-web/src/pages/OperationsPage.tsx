import { useState } from "react";
import { useForm } from "react-hook-form";
import { motion } from "framer-motion";
import { Calculator, ArrowRightLeft } from "lucide-react";
import { cn } from "@/lib/utils";

interface NDFResult {
  forwardRate: number;
  points: number;
  usdValue: number;
  brlValue: number;
}

export default function OperationsPage() {
  const [result, setResult] = useState<NDFResult | null>(null);

  const { register, handleSubmit, reset } = useForm<{
    spotRate: number;
    days: number;
    brlRate: number;
    amountUsd: number;
  }>({
    defaultValues: {
      spotRate: 5.2350,
      days: 30,
      brlRate: 10.75,
      amountUsd: 1000000,
    },
  });

  const calculateNDF = (data: any) => {
    const { spotRate, days, brlRate, amountUsd } = data;

    // NDF formula: F = S * e^(r_brl * t)
    const t = days / 365;
    const forwardRate = spotRate * Math.exp(brlRate / 100 * t);
    const points = forwardRate - spotRate;
    const usdValue = amountUsd;
    const brlValue = amountUsd * forwardRate;

    setResult({
      forwardRate,
      points,
      usdValue,
      brlValue,
    });
  };

  const formatCurrency = (value: number, currency: "BRL" | "USD") => {
    return new Intl.NumberFormat("pt-BR", {
      style: "currency",
      currency,
      minimumFractionDigits: 2,
    }).format(value);
  };

  return (
    <div className="space-y-8">
      <motion.div
        initial={{ opacity: 0, y: -20 }}
        animate={{ opacity: 1, y: 0 }}
        className="flex items-center justify-between"
      >
        <div>
          <h1 className="text-3xl font-bold text-white">Operações</h1>
          <p className="text-gray-400 mt-1">Calculadora NDF e câmbio spot</p>
        </div>
      </motion.div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Calculator */}
        <motion.div
          initial={{ opacity: 0, x: -20 }}
          animate={{ opacity: 1, x: 0 }}
          className="lg:col-span-2"
        >
          <div className="glass border-white/10 rounded-xl p-6">
            <div className="flex items-center gap-3 mb-6">
              <div className="p-2 rounded-lg bg-crimson-gradient">
                <Calculator className="w-6 h-6 text-white" />
              </div>
              <h2 className="text-xl font-semibold text-white">
                Calculadora NDF
              </h2>
            </div>

            <form onSubmit={handleSubmit(calculateNDF)} className="space-y-6">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div>
                  <label className="block text-sm font-medium text-gray-300 mb-2">
                    Taxa Spot (USD/BRL)
                  </label>
                  <input
                    {...register("spotRate", { required: true })}
                    type="number"
                    step="0.0001"
                    className="w-full px-4 py-3 rounded-lg bg-black/30 border border-white/20 text-white focus:outline-none focus:ring-2 focus:ring-crimson-500 focus:border-transparent transition-all"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-300 mb-2">
                    Taxa BRL (a.a. %)
                  </label>
                  <input
                    {...register("brlRate", { required: true })}
                    type="number"
                    step="0.01"
                    className="w-full px-4 py-3 rounded-lg bg-black/30 border border-white/20 text-white focus:outline-none focus:ring-2 focus:ring-crimson-500 focus:border-transparent transition-all"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-300 mb-2">
                    Prazo (dias)
                  </label>
                  <input
                    {...register("days", { required: true })}
                    type="number"
                    min="1"
                    max="365"
                    className="w-full px-4 py-3 rounded-lg bg-black/30 border border-white/20 text-white focus:outline-none focus:ring-2 focus:ring-crimson-500 focus:border-transparent transition-all"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-300 mb-2">
                    Montante USD
                  </label>
                  <input
                    {...register("amountUsd", { required: true })}
                    type="number"
                    min="1"
                    className="w-full px-4 py-3 rounded-lg bg-black/30 border border-white/20 text-white focus:outline-none focus:ring-2 focus:ring-crimson-500 focus:border-transparent transition-all"
                  />
                </div>
              </div>

              <div className="flex gap-4">
                <button
                  type="submit"
                  className="flex-1 py-3 px-6 bg-crimson-gradient hover:from-crimson-600 hover:to-crimson-800 text-white font-semibold rounded-lg shadow-lg shadow-crimson-500/25 transition-all flex items-center justify-center gap-2"
                >
                  <ArrowRightLeft className="w-5 h-5" />
                  Calcular
                </button>
                <button
                  type="button"
                  onClick={() => reset()}
                  className="py-3 px-6 bg-white/10 hover:bg-white/20 text-white font-medium rounded-lg transition-all"
                >
                  Limpar
                </button>
              </div>
            </form>
          </div>
        </motion.div>

        {/* Results */}
        <motion.div
          initial={{ opacity: 0, x: 20 }}
          animate={{ opacity: 1, x: 0 }}
        >
          <div className="glass border-white/10 rounded-xl p-6 h-full">
            <h2 className="text-xl font-semibold text-white mb-6">
              Resultado
            </h2>

            {result ? (
              <motion.div
                initial={{ opacity: 0, scale: 0.95 }}
                animate={{ opacity: 1, scale: 1 }}
                className="space-y-6"
              >
                <div className="space-y-4">
                  <div className="flex justify-between items-center">
                    <span className="text-gray-400">Taxa Forward:</span>
                    <span className="text-xl font-bold text-white">
                      {result.forwardRate.toFixed(4)}
                    </span>
                  </div>

                  <div className="flex justify-between items-center">
                    <span className="text-gray-400">Pontos NDF:</span>
                    <span
                      className={cn(
                        "text-lg font-bold",
                        result.points >= 0 ? "text-green-400" : "text-red-400"
                      )}
                    >
                      {result.points >= 0 ? "+" : ""}
                      {result.points.toFixed(4)}
                    </span>
                  </div>

                  <div className="border-t border-white/10 my-4" />

                  <div className="space-y-3">
                    <div className="flex justify-between">
                      <span className="text-gray-400">Valor USD:</span>
                      <span className="text-white">
                        {formatCurrency(result.usdValue, "USD")}
                      </span>
                    </div>
                    <div className="flex justify-between">
                      <span className="text-gray-400">Valor BRL (Forward):</span>
                      <span className="text-crimson-400 font-bold">
                        {formatCurrency(result.brlValue, "BRL")}
                      </span>
                    </div>
                  </div>
                </div>

                <div className="pt-4 border-t border-white/10">
                  <button className="w-full py-3 px-4 bg-crimson-gradient hover:from-crimson-600 hover:to-crimson-800 text-white font-medium rounded-lg transition-all">
                    Executar Operação
                  </button>
                </div>
              </motion.div>
            ) : (
              <div className="flex flex-col items-center justify-center h-40 text-gray-400">
                <Calculator className="w-12 h-12 mb-4 opacity-50" />
                <p className="text-sm">Preencha os dados e clique em Calcular</p>
              </div>
            )}
          </div>
        </motion.div>
      </div>
    </div>
  );
}