-- HITC SMS Integration: the bundle's script deployments and their status (read-only).
-- Expect RELEASED for the Send SMS Suitelet, Receive SMS Suitelet, Send SMS RESTlet, the workflow action
-- (one row per record type it can run on) and the two user events. HITC SMS Status Sync ships NOTSCHEDULED:
-- if it still is, Delivery Status never moves past queued/accepted. HITC Send SMS - Scheduled is normally
-- NOTSCHEDULED, because scripts start it on demand.
SELECT
  s.scriptid AS script,
  s.name AS script_name,
  d.scriptid AS deployment,
  d.status,
  d.isdeployed,
  d.recordtype
FROM scriptdeployment d
JOIN script s ON s.id = d.script
WHERE s.scriptid IN (
  'customscript_hitc_send_sms_sl', 'customscript_hitc_sms_receive_sl', 'customscript_hitc_sms_send_rl',
  'customscript_hitc_send_sms_wfa', 'customscript_hitc_sms_send_ss', 'customscript_hitc_sms_status_sync',
  'customscript_hitc_sms_message_ue', 'customscript_hitc_sms_config_ue', 'customscript_hitc_sms_config_cl'
)
ORDER BY s.scriptid, d.scriptid
