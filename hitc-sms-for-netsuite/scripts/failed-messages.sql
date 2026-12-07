-- HITC SMS Integration: outgoing messages Twilio reported as failed or undelivered in the last 30 days (read-only).
-- Only shows results if HITC SMS Status Sync is scheduled, since that's what sets these statuses.
-- Look each one up in the Twilio Console's messaging logs by twilio_sid for the error code and reason.
SELECT * FROM (
  SELECT
    m.id,
    TO_CHAR(m.created, 'YYYY-MM-DD HH24:MI') AS sent,
    BUILTIN.DF(m.custrecord_hitc_sms_message_entity) AS recipient,
    m.custrecord_hitc_sms_message_to_phone AS to_phone,
    m.custrecord_hitc_sms_message_status AS status,
    m.custrecord_hitc_sms_message_sid AS twilio_sid,
    SUBSTR(m.custrecord_hitc_sms_message_text, 1, 160) AS message
  FROM customrecord_hitc_sms_message m
  WHERE m.custrecord_hitc_sms_message_direction = 1
    AND m.custrecord_hitc_sms_message_status IN ('failed', 'undelivered')
    AND m.created >= SYSDATE - 30
  ORDER BY m.id DESC
)
WHERE ROWNUM <= 50
ORDER BY id DESC
