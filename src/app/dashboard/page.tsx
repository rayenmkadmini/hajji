import { getCurrentUser } from "@/lib/auth-utils";
import { redirect } from "next/navigation";

export const dynamic = "force-dynamic";

export default async function DashboardPage() {
  const user = await getCurrentUser();

  if (!user) {
    redirect("/login");
  }

  return (
    <div>
      <h1 className="text-2xl font-bold mb-6">Dashboard</h1>
      <div className="bg-white rounded-lg shadow p-6">
        <h2 className="text-lg font-semibold mb-4">Welcome, {user.email}</h2>
        <p className="text-gray-600">
          Your roles: {user.roles.map((r) => r.name).join(", ") || "None assigned"}
        </p>
        <p className="text-gray-600">
          Accessible branches: {user.branches.length}
        </p>
        <p className="text-gray-600">
          Permissions: {user.permissions.length}
        </p>
      </div>
    </div>
  );
}
