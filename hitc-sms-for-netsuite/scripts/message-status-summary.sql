-- HITC SMS Integration: messages in the last 30 days by direction and Delivery Status (read-only).
-- Outgoing messages all at queued/accepted usually means HITC SMS Status Sync isn't scheduled.
-- No incoming messages at all usually means the Twilio webhook isn't reaching the Receive SMS Suitelet.
-- Incoming 'receiving' and 'received' both mean the message arrived.
SELECT
  BUILTIN.DF(m.custrecord_hitc_sms_message_direction) AS direction,
  NVL(m.custrecord_hitc_sms_message_status, '(blank)') AS status,
  COUNT(*) AS messages,
  TO_CHAR(MAX(m.created), 'YYYY-MM-DD HH24:MI') AS latest
FROM customrecord_hitc_sms_message m
WHERE m.created >= SYSDATE - 30
GROUP BY BUILTIN.DF(m.custrecord_hitc_sms_message_direction), NVL(m.custrecord_hitc_sms_message_status, '(blank)')
ORDER BY 1, 3 DESC
