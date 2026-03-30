import { Link } from "wouter";
import { motion } from "framer-motion";
import { Home } from "lucide-react";

export default function NotFound() {
  return (
    <div className="min-h-[60vh] flex items-center justify-center">
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        className="text-center"
      >
        <h1 className="text-6xl font-bold text-white mb-4">404</h1>
        <p className="text-xl text-gray-400 mb-8">
          Página não encontrada
        </p>
        <Link
          href="/"
          className="inline-flex items-center gap-2 px-6 py-3 bg-crimson-gradient hover:from-crimson-600 hover:to-crimson-800 text-white font-medium rounded-lg transition-all"
        >
          <Home className="w-5 h-5" />
          Voltar ao Dashboard
        </Link>
      </motion.div>
    </div>
  );
}