import { createClient } from "@/lib/supabase/server";
import type { AuthEventType } from "@/types/auth";

// Server-side audit logging
export async function logAuthEventServer(
  userId: string | null,
  eventType: AuthEventType | string,
  metadata: Record<string, unknown> = {},
  ipAddress?: string,
  userAgent?: string
): Promise<void> {
  const supabase = await createClient();

  try {
    await supabase.from("auth_events").insert({
      user_id: userId,
      event_type: eventType,
      ip_address: ipAddress ?? null,
      user_agent: userAgent ?? null,
      metadata,
    });
  } catch (error) {
    console.error("Failed to log auth event:", error);
  }
}

export async function logAuditEvent(
  userId: string,
  action: string,
  tableName: string,
  recordId: string | null,
  oldData: Record<string, unknown> | null,
  newData: Record<string, unknown> | null,
  ipAddress?: string
): Promise<void> {
  const supabase = await createClient();

  try {
    await supabase.from("audit_logs").insert({
      user_id: userId,
      action,
      table_name: tableName,
      record_id: recordId,
      old_data: oldData,
      new_data: newData,
      ip_address: ipAddress ?? null,
    });
  } catch (error) {
    console.error("Failed to log audit event:", error);
  }
}
