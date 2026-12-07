-- HITC SMS Integration: incoming messages nobody has marked Processed, newest first (read-only, up to 50).
-- sender is empty when the reply couldn't be matched to a NetSuite record. message is empty for a picture
-- message (the images are attached to the SMS Message record).
SELECT * FROM (
  SELECT
    m.id,
    TO_CHAR(m.created, 'YYYY-MM-DD HH24:MI') AS received,
    BUILTIN.DF(m.custrecord_hitc_sms_message_entity) AS sender,
    m.custrecord_hitc_sms_message_from_phone AS from_phone,
    SUBSTR(m.custrecord_hitc_sms_message_text, 1, 160) AS message
  FROM customrecord_hitc_sms_message m
  WHERE m.custrecord_hitc_sms_message_direction = 2
    AND NVL(m.custrecord_hitc_sms_message_processed, 'F') = 'F'
    AND m.isinactive = 'F'
  ORDER BY m.id DESC
)
WHERE ROWNUM <= 50
ORDER BY id DESC
