import { Routes, Route, Navigate } from "wouter";
import { Toaster } from "sonner";
import Layout from "@/components/Layout";
import LoginPage from "@/pages/LoginPage";
import DashboardPage from "@/pages/DashboardPage";
import OperationsPage from "@/pages/OperationsPage";
import ChatPage from "@/pages/ChatPage";
import NotFound from "@/pages/NotFound";
import { useAuth } from "@/hooks/useAuth";

function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const { user, isLoading } = useAuth();
  if (isLoading) return <div>Loading...</div>;
  if (!user) return <Navigate to="/login" />;
  return children;
}

export default function App() {
  return (
    <>
      <Routes>
        <Route path="/login" component={LoginPage} />

        <Route path="/" component={() => (
          <ProtectedRoute>
            <Layout>
              <DashboardPage />
            </Layout>
          </ProtectedRoute>
        )} />

        <Route path="/operacoes" component={() => (
          <ProtectedRoute>
            <Layout>
              <OperationsPage />
            </Layout>
          </ProtectedRoute>
        )} />

        <Route path="/chat" component={() => (
          <ProtectedRoute>
            <Layout>
              <ChatPage />
            </Layout>
          </ProtectedRoute>
        )} />

        <Route path="*" component={NotFound} />
      </Routes>

      <Toaster position="top-right" richColors />
    </>
  );
}