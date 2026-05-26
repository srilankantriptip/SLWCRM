-- ============================================================
-- Fix Supabase Realtime delivery for messages and conversations.
--
-- Without REPLICA IDENTITY FULL, Supabase Realtime cannot evaluate
-- the JOIN-based RLS policies on these tables for UPDATE/DELETE
-- events. The realtime server needs the full old row to check:
--
--   EXISTS (SELECT 1 FROM conversations
--           WHERE conversations.id = messages.conversation_id
--             AND conversations.user_id = auth.uid())
--
-- Without it, UPDATE events (status changes: sent → delivered → read)
-- are silently dropped for clients whose JWT the server can't verify
-- against the old row. INSERT events are unaffected (they only need
-- the new row), but setting FULL here covers all event types cleanly.
--
-- Trade-off: slightly larger WAL records per UPDATE/DELETE. Acceptable
-- for these tables — message rows are small and update frequency is
-- bounded by the WhatsApp 24-hour session rate.
-- ============================================================

ALTER TABLE messages      REPLICA IDENTITY FULL;
ALTER TABLE conversations REPLICA IDENTITY FULL;
