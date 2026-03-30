import { motion } from "framer-motion";
import { TrendingUp, TrendingDown, Activity, DollarSign } from "lucide-react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { cn } from "@/lib/utils";

const stats = [
  {
    title: "USD/BRL",
    value: "5.2394",
    change: "+0.68%",
    trend: "up" as const,
  },
  {
    title: "EUR/BRL",
    value: "6.0289",
    change: "-2.87%",
    trend: "down" as const,
  },
  {
    title: "Posição do Dia",
    value: "NEUTRA",
    change: "0.00%",
    trend: "neutral" as const,
  },
  {
    title: "Risco Global",
    value: "MEDIUM",
    change: "45%",
    trend: "neutral" as const,
  },
];

const recentOps = [
  { id: 1, type: "COMPRA", pair: "USD/BRL", amount: "1,000,000", rate: 5.2350, time: "10:42" },
  { id: 2, type: "VENDA", pair: "EUR/BRL", amount: "500,000", rate: 6.0320, time: "10:15" },
  { id: 3, type: "COMPRA", pair: "GBP/BRL", amount: "750,000", rate: 6.4180, time: "09:50" },
];

export default function DashboardPage() {
  return (
    <div className="space-y-8">
      <motion.div
        initial={{ opacity: 0, y: -20 }}
        animate={{ opacity: 1, y: 0 }}
        className="flex items-center justify-between"
      >
        <div>
          <h1 className="text-3xl font-bold text-white">Dashboard</h1>
          <p className="text-gray-400 mt-1">
            Visão geral do mercado e operações
          </p>
        </div>
        <div className="text-sm text-gray-400">
          {new Date().toLocaleDateString("pt-BR", {
            weekday: "long",
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
          })}
        </div>
      </motion.div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        {stats.map((stat, idx) => (
          <motion.div
            key={stat.title}
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: idx * 0.1 }}
          >
            <Card className="glass border-white/10 bg-gradient-to-br from-white/5 to-white/0">
              <CardHeader className="pb-3">
                <CardTitle className="text-sm font-medium text-gray-400">
                  {stat.title}
                </CardTitle>
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold text-white mb-1">
                  {stat.value}
                </div>
                <div
                  className={cn(
                    "text-sm font-medium flex items-center gap-1",
                    stat.trend === "up"
                      ? "text-green-400"
                      : stat.trend === "down"
                      ? "text-red-400"
                      : "text-gray-400"
                  )}
                >
                  {stat.trend === "up" && <TrendingUp className="w-4 h-4" />}
                  {stat.trend === "down" && <TrendingDown className="w-4 h-4" />}
                  {stat.change}
                </div>
              </CardContent>
            </Card>
          </motion.div>
        ))}
      </div>

      {/* Main Content Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Market Overview */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
          className="lg:col-span-2"
        >
          <Card className="glass border-white/10">
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Activity className="w-5 h-5 text-crimson-500" />
                Mercado em Tempo Real
              </CardTitle>
            </CardHeader>
            <CardContent>
              <div className="space-y-4">
                {["USD/BRL", "EUR/BRL", "GBP/BRL", "JPY/BRL"].map((pair, idx) => (
                  <div
                    key={pair}
                    className="flex items-center justify-between p-3 rounded-lg bg-white/5 hover:bg-white/10 transition-colors"
                  >
                    <span className="font-medium text-white">{pair}</span>
                    <div className="flex items-center gap-4">
                      <span className="text-gray-300">
                        {(Math.random() * 10 + 1).toFixed(4)}
                      </span>
                      <span
                        className={cn(
                          "text-sm font-medium px-2 py-1 rounded",
                          Math.random() > 0.5
                            ? "bg-green-500/20 text-green-400"
                            : "bg-red-500/20 text-red-400"
                        )}
                      >
                        {Math.random() > 0.5 ? "+" : "-"}
                        {(Math.random() * 2).toFixed(2)}%
                      </span>
                    </div>
                  </div>
                ))}
              </div>
            </CardContent>
          </Card>
        </motion.div>

        {/* Quick Actions */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.5 }}
        >
          <Card className="glass border-white/10 h-full">
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <DollarSign className="w-5 h-5 text-crimson-500" />
                Ações Rápidas
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-3">
              <button className="w-full py-3 px-4 bg-crimson-gradient hover:from-crimson-600 hover:to-crimson-800 text-white font-medium rounded-lg transition-all">
                Nova Operação
              </button>
              <button className="w-full py-3 px-4 bg-white/10 hover:bg-white/20 text-white font-medium rounded-lg transition-all">
                Exportar Histórico
              </button>
              <button className="w-full py-3 px-4 bg-white/10 hover:bg-white/20 text-white font-medium rounded-lg transition-all">
                Chat CâmbioBot
              </button>
              <button className="w-full py-3 px-4 bg-white/10 hover:bg-white/20 text-white font-medium rounded-lg transition-all">
                Configurações
              </button>
            </CardContent>
          </Card>
        </motion.div>
      </div>

      {/* Recent Operations */}
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ delay: 0.6 }}
      >
        <Card className="glass border-white/10">
          <CardHeader>
            <CardTitle>Operações Recentes</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead>
                  <tr className="border-b border-white/10">
                    <th className="text-left py-3 px-4 text-sm font-medium text-gray-400">
                      Hora
                    </th>
                    <th className="text-left py-3 px-4 text-sm font-medium text-gray-400">
                      Tipo
                    </th>
                    <th className="text-left py-3 px-4 text-sm font-medium text-gray-400">
                      Par
                    </th>
                    <th className="text-right py-3 px-4 text-sm font-medium text-gray-400">
                      Valor
                    </th>
                    <th className="text-right py-3 px-4 text-sm font-medium text-gray-400">
                      Taxa
                    </th>
                  </tr>
                </thead>
                <tbody>
                  {recentOps.map((op) => (
                    <tr
                      key={op.id}
                      className="border-b border-white/5 hover:bg-white/5 transition-colors"
                    >
                      <td className="py-3 px-4 text-sm text-gray-400">{op.time}</td>
                      <td className="py-3 px-4">
                        <span
                          className={cn(
                            "text-xs font-medium px-2 py-1 rounded",
                            op.type === "COMPRA"
                              ? "bg-green-500/20 text-green-400"
                              : "bg-red-500/20 text-red-400"
                          )}
                        >
                          {op.type}
                        </span>
                      </td>
                      <td className="py-3 px-4 text-white font-medium">{op.pair}</td>
                      <td className="py-3 px-4 text-right text-gray-300">
                        {op.amount}
                      </td>
                      <td className="py-3 px-4 text-right text-gray-300">
                        {op.rate.toFixed(4)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </CardContent>
        </Card>
      </motion.div>
    </div>
  );
}