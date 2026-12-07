# Troubleshooting HITC SMS Integration

Start by looking at the real setup. With a connector, run `scripts/list-sms-configurations.sql`, `scripts/list-sms-script-deployments.sql` and `scripts/message-status-summary.sql`. Then match the symptom below. Without a connector, ask for the exact error text, the SMS Message record (if one was created), and a screenshot of the SMS Configuration with the Auth Token fields hidden.

Two places hold most answers:

- **The Twilio Console's messaging logs** (Monitor > Logs > Messaging) show every message Twilio accepted, its final status and any error code. A message Twilio accepted can still fail later at the carrier.
- **NetSuite script execution logs** (Customization > Scripting > Script Deployments > the deployment > Execution Log) for HITC Send SMS Suitelet, HITC Receive SMS Suitelet, HITC Send SMS Workflow Action, HITC Send SMS - RESTlet and HITC SMS Status Sync.

## Sending

| Symptom or message | Likely cause and fix |
|---|---|
| `No SMS Configuration found for subsidiary …` | No **active** SMS Configuration for the subsidiary used. The bundle uses the subsidiary it's given, else the recipient's primary subsidiary, else the sending user's (for scheduled scripts, the system user's). Create one, or pass the subsidiary (workflow **Subsidiary** parameter, `subsidiaryId` in `hitc_sms_api`). |
| `No phone number was found for recipient …` | The recipient's phone field is empty. Check which field is used: the configuration's **Default Phone Field**, unless overridden (Send to choice or phone field override on the Send SMS page, **Recipient Phone Field Id** in a workflow, `phoneFieldId` in a script). |
| `Phone number "…" could not be interpreted as a valid phone number…` | The number isn't in international format and couldn't be converted safely, for example a UK number on a customer whose billing address is in the US. Store it as `+44 7700 900123`. Numbers are read using the recipient's billing country, then their subsidiary's country, then the company's. |
| Twilio returns 401, or error 20003 | Twilio rejected the credentials. Re-enter the Auth Token on the SMS Configuration (paste into **Actual Auth Token**, save). Common reasons: the token was rotated in Twilio; the configuration was saved before upgrading to 1.3.11 (every configuration needs the token re-entered after that upgrade); the Account SID doesn't belong to the same Twilio account as the token; or a customer script is calling Twilio directly with the bundle's credential (use `hitc_sms_api` instead). |
| `No valid license was found` / `No valid HITC SMS license was found.` | The HITC licence check failed. Contact HITC (see SKILL.md). Incoming messages also aren't recorded until it's fixed. |
| Error 21211 | Twilio says the number isn't valid. Check it, including the country code. |
| Error 21408 | The Twilio account isn't allowed to text that country. Enable it in the Twilio Console's Geo permissions for messaging. |
| Error 21608 | The Twilio account is a trial (or lacks an approved compliance profile) and the number isn't verified. Verify the number in Twilio or upgrade the account. |
| Error 21610 | The recipient replied STOP. Twilio won't send to them until they reply START. Don't try to work around it. |
| Error 21614 | The number can't receive texts, typically a landline. |
| Error 30034 | US A2P 10DLC: the sending number isn't registered. Register it in Twilio. |
| Error 63016 | WhatsApp: more than 24 hours since the person last messaged you, so only an approved WhatsApp template can be sent. The bundle sends free text, so wait for them to message you or contact them another way. |
| "Success", but the text never arrived | Look the message up in the Twilio Console by its **Twilio SID** (on the SMS Message record). Twilio accepting a message only means it was queued; the carrier can still reject it. Typical reasons: trial restrictions, unregistered US numbers (30034), carrier filtering (30007), unreachable or invalid handsets (30003, 30005, 30006), or sending abroad from a number that isn't allowed to. |
| Nothing arrives from a sandbox or Release Preview account | Expected: sends are simulated unless **Allow Sending SMS in Sandbox / RP** is ticked. Simulated records have a Twilio SID starting `SMS_TEST_`. |
| Sent from the wrong number | If **Send from User Phone Number** is ticked and the sender's employee record has a number in the Default Phone Field, that number is used, even over a From number set on the send. Otherwise a From number set on the send is used (Send SMS page advanced options, workflow **From Phone Number**, `fromPhone`), and failing that the **Default From Phone Number**. Note: the **From Phone** field on outgoing SMS Message records always shows the configuration's default, even when another number was used. |
| Message cut short | Twilio's limit is 1,600 characters, and the bundle cuts anything longer. Unicode messages (emoji, curly quotes and many non-Latin scripts) have a lower limit. |
| Links not shortened | **Shorten URLs** needs a **Messaging Service Id** and link shortening set up for that service in Twilio. |

## Workflow actions and scripts

| Symptom | Likely cause and fix |
|---|---|
| Workflow action isn't offered, or is skipped | The HITC Send SMS Workflow Action isn't deployed to that record type. It ships deployed to Estimates, Sales Orders and Item Fulfillments only. Add a deployment for the record type (see `setup.md`, step 7). |
| Workflow runs but no text | Read the HITC Send SMS Workflow Action execution log; the workflow continues even when a send fails. Check that **Recipient Field Id** names a field on that record, that the recipient has a number, and the **Subsidiary** parameter. |
| A workflow text shows "undefined", "null" or a gap where a field value should be | The `${fieldid}` tag names a field that's empty or isn't on that record. Use the field's internal ID from the record it runs on. |
| `hitc_sms_api` returns `success: false` | Read `result.message`; it carries the same errors as above. "The HITC Send SMS RESTlet returned …" means the call itself failed: check the RESTlet's deployment is Released and the calling role can use it. It's for server scripts only. |
| A custom script that posted to the Send SMS Suitelet URL stopped working after 1.3.11 | The Suitelet now requires a login. Switch the script to `hitc_sms_api`. |
| Insufficient permission errors | The role running the send needs access to the SMS Message and HITC SMS Configuration records (see `setup.md`, step 6). |

## Receiving replies

| Symptom | Likely cause and fix |
|---|---|
| Replies don't appear in NetSuite at all | 1. Check the Twilio number's **A message comes in** webhook is the **External URL** of the HITC Receive SMS Suitelet deployment (and, if the number is in a Messaging Service, the service's incoming settings). 2. In the Twilio Console's messaging logs, see whether Twilio called the webhook and what it got back. 3. Read the HITC Receive SMS Suitelet execution log (next row). |
| Receive Suitelet log says `Rejected: no active SMS Configuration for Twilio account …` | No active configuration has that Account SID. Fix the SID or reactivate the configuration. |
| Receive Suitelet log mentions re-entering the Auth Token, or Twilio returned 401 | Re-enter the Auth Token on the configuration. This is required once after upgrading to 1.3.11. |
| Receive Suitelet log says `No valid license` | Licence problem: the message isn't recorded and no reply is sent. Contact HITC. |
| Reply filed under the wrong customer or contact | Expected behaviour when a number is shared. A reply goes to the record of the **most recent outgoing message** sent to that number. If there isn't one, it goes to an active entity whose phone field holds that number (all the standard phone fields are checked when Default Phone Field is a standard one). With no match, the SMS Message has no Entity. |
| Reply appears with no Entity | Nobody has been texted at that number from NetSuite and no entity has it in the checked phone field, or it's stored in a format that doesn't match. Store numbers in international format. |
| Picture messages arrive without images | Check **MMS File Cabinet Folder** is a valid folder internal ID. Images are saved as files named `MMS <record ID> <n>` and attached to the SMS Message record. |
| Senders get an auto-reply | Every recorded incoming message gets the **Inbound Reply Text**. It's a required field, so it can be reworded but not turned off. |

## Delivery status

| Symptom | Likely cause and fix |
|---|---|
| Outgoing statuses stuck on `queued` or `accepted` | The **HITC SMS Status Sync** script ships Not Scheduled. Schedule it daily (see `setup.md`, step 5). It only checks the previous day's messages, so statuses from before it was scheduled stay as they are; check those in the Twilio Console. |
| Incoming messages show `receiving` | Normal: it means the message arrived. |
| Blank status | Messages recorded before version 1.3.10 have no status. |

## Send SMS page

| Message | Meaning and fix |
|---|---|
| "Couldn't load the conversation… Your role may need permission to view SMS Messages." | Grant the role View on SMS Message (see `setup.md`, step 6). |
| "Record … wasn't found, or your role can't see it." | Wrong internal ID in the link, or the role can't view that record. |
| "New replies and delivery updates have stopped (…). Reload the page to see them." | A background refresh failed (for example the session expired or the network dropped). Reloading the page restarts it. |
| "Couldn't fill in ${…} for this recipient." | A template's merge tag has no value for this recipient or transaction. Edit the text or fill in the field. |
| No templates offered | No active SMS Templates, or the role can't view the SMS Template record. |
