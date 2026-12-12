import { createClient } from "@/lib/supabase/server";
import type { AuthUser, Profile, Role, UserBranch, Permission } from "@/types/auth";

// Get the current authenticated user with their profile, roles, branches, and permissions
export async function getCurrentUser(): Promise<AuthUser | null> {
  const supabase = await createClient();

  const {
    data: { user },
    error: authError,
  } = await supabase.auth.getUser();

  if (authError || !user) {
    return null;
  }

  // Get profile
  const { data: profile } = await supabase
    .from("profiles")
    .select("*")
    .eq("id", user.id)
    .single();

  // Get user roles
  const { data: userRoles } = await supabase
    .from("user_roles")
    .select("role_id, branch_id, roles(id, name, description)")
    .eq("user_id", user.id)
    .eq("is_active", true);

  // Get user branches
  const { data: userBranches } = await supabase
    .from("user_branches")
    .select("*")
    .eq("user_id", user.id)
    .eq("is_active", true);

  // Get permissions through roles
  const roleIds = userRoles?.map((ur) => ur.role_id) ?? [];
  let permissions: Permission[] = [];

  if (roleIds.length > 0) {
    const { data: rolePermissions } = await supabase
      .from("role_permissions")
      .select("permission_id, permission_definitions(id, code, module, action, description, is_system)")
      .in("role_id", roleIds);

    permissions = (rolePermissions ?? [])
      .map((rp) => rp.permission_definitions as unknown as Permission)
      .filter(Boolean);
  }

  const roles: Role[] = (userRoles ?? [])
    .map((ur) => ur.roles as unknown as Role)
    .filter(Boolean);

  return {
    id: user.id,
    email: user.email ?? "",
    profile: profile as Profile | null,
    roles,
    branches: (userBranches ?? []) as UserBranch[],
    permissions,
  };
}

// Check if user has a specific permission
export async function hasPermissionServer(
  userId: string,
  permissionCode: string,
  branchId?: string
): Promise<boolean> {
  const supabase = await createClient();

  // Get user's roles
  const { data: userRoles } = await supabase
    .from("user_roles")
    .select("role_id, branch_id")
    .eq("user_id", userId)
    .eq("is_active", true);

  if (!userRoles || userRoles.length === 0) {
    return false;
  }

  // Check if any role has the permission
  const roleIds = userRoles.map((ur) => ur.role_id);

  // Build query for role permissions
  let query = supabase
    .from("role_permissions")
    .select("permission_id, permission_definitions(code)")
    .in("role_id", roleIds)
    .eq("permission_definitions.code", permissionCode);

  // If branch_id is specified, check branch-specific permissions
  if (branchId) {
    query = query.or(`branch_id.is.null,branch_id.eq.${branchId}`);
  }

  const { data } = await query;

  return (data ?? []).length > 0;
}

// Require permission (throws if not authorized)
export async function requirePermission(
  userId: string,
  permissionCode: string,
  branchId?: string
): Promise<void> {
  const authorized = await hasPermissionServer(userId, permissionCode, branchId);
  if (!authorized) {
    throw new Error(`Unauthorized: Missing permission ${permissionCode}`);
  }
}

// Check if user can access a branch
export async function canAccessBranch(userId: string, branchId: string): Promise<boolean> {
  const supabase = await createClient();

  // Super admins can access all branches
  const { data: profile } = await supabase
    .from("profiles")
    .select("role_id, roles(name)")
    .eq("id", userId)
    .single();

  const role = profile?.roles as unknown as { name: string } | null;
  if (role?.name === "Super Administrator") {
    return true;
  }

  // Check user_branches
  const { data: userBranch } = await supabase
    .from("user_branches")
    .select("id")
    .eq("user_id", userId)
    .eq("branch_id", branchId)
    .eq("is_active", true)
    .single();

  return !!userBranch;
}

// Get user's accessible branches
export async function getUserBranches(userId: string): Promise<string[]> {
  const supabase = await createClient();

  const { data: profile } = await supabase
    .from("profiles")
    .select("role_id, roles(name)")
    .eq("id", userId)
    .single();

  const role = profile?.roles as unknown as { name: string } | null;
  if (role?.name === "Super Administrator" || role?.name === "Business Owner" || role?.name === "General Manager") {
    // Admins can access all branches
    const { data: allBranches } = await supabase.from("branches").select("id");
    return (allBranches ?? []).map((b) => b.id);
  }

  const { data: userBranches } = await supabase
    .from("user_branches")
    .select("branch_id")
    .eq("user_id", userId)
    .eq("is_active", true);

  return (userBranches ?? []).map((ub) => ub.branch_id);
}
