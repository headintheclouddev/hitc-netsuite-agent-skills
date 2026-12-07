-- HITC SMS Integration: every SMS Configuration and its key settings (read-only).
-- The Twilio Account SID is masked and the Auth Token GUID is only reported as set or missing.
-- Look for: more than one active configuration per subsidiary; a missing Auth Token; from_phone not in
-- international format; allow_sandbox_sending = T in production; shorten_urls = T without a messaging_service.
SELECT
  c.id,
  c.name,
  c.isinactive,
  BUILTIN.DF(c.custrecord_hitc_sms_config_subsidiary) AS subsidiary,
  CASE WHEN c.custrecord_hitc_sms_config_account_id IS NULL THEN 'missing'
       ELSE 'AC...' || SUBSTR(c.custrecord_hitc_sms_config_account_id, -4) END AS account_sid,
  CASE WHEN c.custrecord_hitc_sms_config_token_guid IS NULL THEN 'missing' ELSE 'set' END AS auth_token,
  c.custrecord_hitc_sms_config_from_phone AS from_phone,
  c.custrecord_hitc_sms_config_use_emp_phone AS send_from_user_phone,
  c.custrecord_hitc_sms_config_default_phone AS default_phone_field,
  c.custrecord_hitc_sms_config_enable_sb_rp AS allow_sandbox_sending,
  c.custrecord_hitc_sms_config_mms_folder AS mms_folder,
  c.custrecord_hitc_sms_config_messaging_svc AS messaging_service,
  c.custrecord_hitc_sms_config_shorten_urls AS shorten_urls,
  c.custrecord_hitc_sms_config_use_whats_app AS use_whatsapp,
  c.custrecord_hitc_sms_config_inbound_reply AS inbound_reply
FROM customrecord_hitc_sms_configuration c
ORDER BY c.isinactive, c.id
