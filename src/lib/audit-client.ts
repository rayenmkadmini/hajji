import { createClient } from "@/lib/supabase/client";
import type { AuthEventType } from "@/types/auth";

// Client-side audit logging
export async function logAuthEventClient(
  userId: string | null,
  eventType: AuthEventType | string,
  metadata: Record<string, unknown> = {}
): Promise<void> {
  try {
    const supabase = createClient();
    await supabase.from("auth_events").insert({
      user_id: userId,
      event_type: eventType,
      metadata,
    });
  } catch (error) {
    console.error("Failed to log auth event:", error);
  }
}
