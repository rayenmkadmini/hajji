# Authentication System - Hajji Showroom ERP

## Overview

The authentication system uses Supabase Auth with Next.js SSR integration via `@supabase/ssr`. It provides secure session management, email/password authentication, password recovery, and protected routes.

## Architecture

### Server-Side Authentication

**File:** `src/lib/supabase/server.ts`

```typescript
import { createServerClient } from '@supabase/ssr';
import { cookies } from 'next/headers';

export async function createClient() {
  const cookieStore = await cookies();

  return createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return cookieStore.getAll();
        },
        setAll(cookiesToSet) {
          try {
            cookiesToSet.forEach(({ name, value, options }) =>
              cookieStore.set(name, value, options)
            );
          } catch {
            // Ignore when called from Server Components
          }
        },
      },
    }
  );
}
```

### Client-Side Authentication

**File:** `src/lib/supabase/client.ts`

```typescript
import { createBrowserClient } from '@supabase/ssr';

export function createClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "https://placeholder.supabase.co";
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ?? "placeholder-key";

  return createBrowserClient(url, key);
}
```

### Middleware Protection

**File:** `middleware.ts`

The middleware protects all routes except `/login`, `/auth/callback`, and `/unauthorized`. It validates the session on every request and redirects unauthenticated users to the login page.

## Features Implemented

### 1. Login with Email/Password
- **Route:** `/login`
- **Component:** `src/app/login/page.tsx`
- Validates credentials via Supabase Auth
- Logs authentication events (success/failure)
- Redirects to `/dashboard` on success

### 2. Logout
- Handled via Supabase Auth `signOut()`
- Clears session cookies
- Logs logout event

### 3. Password Recovery
- Uses Supabase Auth built-in password reset flow
- Sends reset email via Supabase
- Redirects to `/auth/callback` after email confirmation

### 4. Session Management
- Secure HTTP-only cookies
- Automatic session refresh
- Configurable session timeout

### 5. Protected Routes
- `/dashboard` - Requires authentication
- `/admin/*` - Requires authentication + admin permissions
- `/unauthorized` - Access denied page

### 6. Authentication Events Logging
All authentication events are logged to `auth_events` table:
- `login_success`
- `login_failed`
- `logout`
- `password_reset`
- `session_expired`
- `account_locked`

## Security Features

- **Server-side validation:** All sensitive operations verify authorization on the server
- **No service-role exposure:** Only anon key used in browser code
- **Secure cookies:** HTTP-only, same-site, secure flags
- **Branch isolation:** Users can only access assigned branches
- **Role-based access:** Permissions checked server-side

## Environment Variables

```env
NEXT_PUBLIC_SUPABASE_URL=your-supabase-url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key  # Server only
```

## Testing

```bash
# TypeScript check
npx tsc --noEmit

# Lint check
npm run lint

# Build
npm run build

# Local Supabase
supabase start
supabase db reset
```