# Environment Configuration: Hajji Showroom ERP

This document outlines the required environment variables for running the application.

## Variables

- `NEXT_PUBLIC_SUPABASE_URL`: The Supabase project URL (Public).
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`: The Supabase anonymous API key (Public).
- `SUPABASE_SERVICE_ROLE_KEY`: The Supabase service role key (Secret - Server side only).

## Local Development Setup

Create a `.env.local` file in the root directory with the appropriate local keys provided by the Supabase CLI upon startup.
