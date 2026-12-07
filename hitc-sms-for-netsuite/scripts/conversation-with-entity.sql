-- HITC SMS Integration: the latest 30 messages with one customer, contact, employee or vendor (read-only).
-- Replace 123 with the record's internal ID before running. Rows come newest first; reverse them to read
-- the conversation in order. direction: Outgoing from NetSuite / Incoming to NetSuite.
-- sent_by is the NetSuite user who sent an outgoing message; it's often blank for messages sent by scheduled scripts.
SELECT * FROM (
  SELECT
    m.id,
    TO_CHAR(m.created, 'YYYY-MM-DD HH24:MI') AS created,
    BUILTIN.DF(m.custrecord_hitc_sms_message_direction) AS direction,
    m.custrecord_hitc_sms_message_status AS status,
    BUILTIN.DF(m.owner) AS sent_by,
    BUILTIN.DF(m.custrecord_hitc_sms_message_transaction) AS transaction,
    m.custrecord_hitc_sms_message_processed AS processed,
    SUBSTR(m.custrecord_hitc_sms_message_text, 1, 500) AS message
  FROM customrecord_hitc_sms_message m
  WHERE m.custrecord_hitc_sms_message_entity = 123
  ORDER BY m.id DESC
)
WHERE ROWNUM <= 30
ORDER BY id DESC
