export default function AdminDashboard() {
  return (
    <div>
      <h1 className="text-2xl font-bold mb-6">Administration Dashboard</h1>
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        <a href="/admin/users" className="block p-6 bg-white rounded-lg shadow hover:shadow-md transition-shadow">
          <h2 className="text-lg font-semibold">User Management</h2>
          <p className="text-gray-600 mt-2">Manage users, roles, and branch assignments</p>
        </a>
        <a href="/admin/roles" className="block p-6 bg-white rounded-lg shadow hover:shadow-md transition-shadow">
          <h2 className="text-lg font-semibold">Role Management</h2>
          <p className="text-gray-600 mt-2">Create and configure roles and permissions</p>
        </a>
        <a href="/admin/permissions" className="block p-6 bg-white rounded-lg shadow hover:shadow-md transition-shadow">
          <h2 className="text-lg font-semibold">Permission Matrix</h2>
          <p className="text-gray-600 mt-2">View and manage permission definitions</p>
        </a>
        <a href="/admin/branches" className="block p-6 bg-white rounded-lg shadow hover:shadow-md transition-shadow">
          <h2 className="text-lg font-semibold">Branch Management</h2>
          <p className="text-gray-600 mt-2">Manage branches and warehouses</p>
        </a>
        <a href="/admin/security" className="block p-6 bg-white rounded-lg shadow hover:shadow-md transition-shadow">
          <h2 className="text-lg font-semibold">Security Overview</h2>
          <p className="text-gray-600 mt-2">Session management and security events</p>
        </a>
        <a href="/admin/audit-logs" className="block p-6 bg-white rounded-lg shadow hover:shadow-md transition-shadow">
          <h2 className="text-lg font-semibold">Audit Logs</h2>
          <p className="text-gray-600 mt-2">View system audit trail</p>
        </a>
      </div>
    </div>
  );
}
