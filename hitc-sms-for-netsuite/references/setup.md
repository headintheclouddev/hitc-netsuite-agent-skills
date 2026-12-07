# Setting up HITC SMS Integration (for administrators)

Read this when an administrator is installing, configuring or extending the bundle. For problems, see `troubleshooting.md`.

## Before you start

- **NetSuite:** the Administrator role, to install the bundle and create its configuration.
- **A Twilio account and a number (or other sender) to send from.** Twilio's free trial has limits: it can only send to verified numbers, only in the country you signed up in, and Twilio's trial page currently says custom message bodies aren't supported for SMS. If test texts don't arrive, check whether the Twilio account is still on trial.
- **Sending to US numbers from a US local (10-digit) number** requires A2P 10DLC registration in Twilio. Unregistered traffic is blocked (Twilio error 30034). Rules for other countries and sender types differ; Twilio's documentation for the destination country is the authority.
- **Decide which phone field you'll text.** NetSuite entities have several phone fields (Phone, Mobile Phone and others). Pick one, keep it clean, and store numbers in international format (`+44 7700 900123`, not `07700 900123`).
- **A HITC licence** for the account. Without a valid licence, the Send SMS page shows "No valid license was found", sends fail, and incoming messages aren't recorded.

## 1. Install the bundle

Go to **Customization > SuiteBundler > Search & Install Bundles**, search for bundle ID **349372** ("Head in the Cloud - SMS Integration"), and install it.

## 2. Create an SMS Configuration

Go to **Setup > Integration > SMS Configuration** and click **New**. Create one per subsidiary that will send texts (one in total without OneWorld).

| Field | What to enter |
|---|---|
| Name | Anything recognisable, such as the subsidiary's name. |
| Subsidiary | Required. The subsidiary this configuration serves. Keep only one active configuration per subsidiary. |
| Twilio Account SID | Required. From the Twilio Console; starts with `AC`. Enter it **before** the Auth Token. |
| Actual Auth Token | Paste the Twilio Auth Token here. **Encoded Auth Token** and **Auth Token GUID** then fill in automatically. The token itself isn't stored, only an encrypted credential that just the bundle's scripts can use. Never type into Auth Token GUID. |
| Default From Phone Number | Required. A number on your Twilio account in international format (such as `+15035550100`), or an alphanumeric sender ID where the destination country allows it. |
| Send from User Phone Number | Optional. When ticked, texts go out from the sending employee's own number (read from the Default Phone Field on their employee record), even if a different From number was chosen for the send. If their record has no number, the usual From number is used. That number must be a valid sender on your Twilio account. |
| Default Phone Field | Required, default `phone`. The entity field the bundle texts, such as `phone`, `mobilephone` or a custom field ID like `custentity_sms_mobile`. Also used to match replies to records. |
| Allow Sending SMS in Sandbox / RP | Leave unticked in production. In a sandbox or Release Preview account, sends are only **simulated** unless this is ticked: an SMS Message record is still created (Twilio SID `SMS_TEST_` plus a number, status `queued`), but nothing is sent. |
| MMS File Cabinet Folder | Required. The **internal ID** (a number) of the File Cabinet folder for images received in picture messages. |
| Inbound Reply Text | Required, default "Your message was received". Texted back automatically every time an incoming message is recorded. |
| Messaging Service Id | Optional. A Twilio Messaging Service SID (starts with `MG`), sent with every message. Useful for Messaging Service features such as link shortening. |
| Shorten URLs | Optional. Asks Twilio to shorten links in messages. Needs a Messaging Service Id and link shortening set up for that service in Twilio. |
| Use WhatsApp | Optional. Sends everything from this configuration by WhatsApp instead of SMS. Needs a WhatsApp sender approved on the Twilio account. |

Save the record.

## 3. Send a test text

1. Open your own employee record and make sure your mobile number is in the field named in **Default Phone Field**, in international format. On a Twilio trial, it must also be a verified number in Twilio.
2. On the **Communication** subtab, find the **SMS Messages** sublist and click **New SMS Message**. This opens the Send SMS page addressed to you.
3. Write a message and send it. You should receive it straight away, and an SMS Message record appears in the sublist with a Twilio SID.

If it fails, the error appears under the message box. See `troubleshooting.md`.

## 4. Receive replies (Twilio webhook)

1. In NetSuite, go to **Customization > Scripting > Scripts**, open **HITC Receive SMS Suitelet**, go to its **Deployments** subtab and open the deployment. Copy the **External URL**.
2. In the Twilio Console, open your phone number's messaging configuration (Phone Numbers > Manage > Active numbers > your number). For **A message comes in**, choose **Webhook**, paste the External URL, and choose **HTTP GET** or **HTTP POST** (1.3.11 accepts both). Save.
3. If the number belongs to a Twilio **Messaging Service**, check the service's own incoming-message settings too, as they can decide where messages go.
4. Reply to your test text from your phone. Refresh your employee record: the reply appears in the SMS Messages sublist, and you receive the Inbound Reply Text.

How it works, for reference: the Receive SMS Suitelet is available without login because Twilio calls it. It trusts only the account and message IDs in the request, fetches the actual message (and any images) from Twilio's API using the matching configuration's credentials, records it once, and then replies. Requests it can't verify are ignored without a reply.

## 5. Keep delivery statuses up to date (Status Sync)

The **HITC SMS Status Sync** scheduled script fetches the previous day's outgoing messages from Twilio for every active configuration and updates their **Delivery Status** to sent, delivered, undelivered or failed. It **ships Not Scheduled**, so until you schedule it, outgoing messages stay at `queued` or `accepted`.

Go to **Customization > Scripting > Script Deployments**, open the **HITC SMS Status Sync** deployment, set **Status** to **Scheduled**, and set a daily schedule. Because it reads the previous day (by Twilio's date, which is UTC), a daily run in the early hours UTC suits it. Messages already delivered, undelivered or failed aren't changed again.

## 6. Give users access (roles and permissions)

The bundle's records use NetSuite's default "require custom record entries permission" access, so a role can only use them if it has been granted permission for each record type (on the role's **Permissions** subtab, **Lists** subtab).

| Who | Needs |
|---|---|
| People who send texts from the Send SMS page | Create on **SMS Message** (and View to see history), View on **HITC SMS Configuration**, View on **SMS Template**, plus normal access to the customers, contacts and transactions they text. |
| People who handle replies | Edit on **SMS Message**, to tick **Processed**. |
| People who maintain templates | Create or Edit on **SMS Template**. |
| Workflow actions, scheduled scripts and scripts using `hitc_sms_api` | The same SMS Message and SMS Configuration access for the role the script runs as. |

**New in 1.3.11:** the Send SMS page now runs with the user's own role. Earlier versions ran it as Administrator, so a role that could send before may need these permissions added after upgrading. If a user sees "Your role may need permission to view SMS Messages", this is the fix.

## 7. Automatic texts with a workflow

The **HITC Send SMS Workflow Action** sends a text from a workflow, for example when a sales order is approved or an item ships.

1. **Check the deployment.** It's deployed to **Estimates, Sales Orders and Item Fulfillments**. For any other record type, add a deployment: Customization > Scripting > Scripts > **HITC Send SMS Workflow Action** > Deploy Script, choose the record type, and set it to Released. Without one, the action doesn't appear for that record type, or is skipped.
2. In the workflow state, click **New Action** and choose **HITC Send SMS Workflow Action**. HITC recommends triggering it **After Record Submit**.
3. Fill in the parameters:

| Parameter | What it does |
|---|---|
| SMS Message | The text. `${fieldid}` tags are replaced with the record's field values (dates are formatted for the user), and `\|n` becomes a new line. You can also build the text with a workflow formula. |
| Recipient Field Id | The field on this record that points to who should get the text, such as `entity` for a transaction's customer. The text goes to that entity's Default Phone Field. |
| To Phone Number | A fixed number to text instead. |
| To Phone Field Id | A phone field on this record to text instead, when there's no recipient record. |
| Recipient Phone Field Id | Use a different phone field on the recipient than the configuration's default, such as `mobilephone`. |
| From Phone Number | Send from a different number than the configuration's default. |
| Subsidiary | Which subsidiary's SMS Configuration to use. If left empty, the recipient's subsidiary is used, then the running user's. Set it when there's no recipient. |

When the record is a transaction, the SMS Message is linked to it and appears on its Communication subtab. If a send fails, the workflow carries on and the reason is written to the workflow action script's execution log.

## 8. Sending from your own scripts (developers)

From 1.3.11, customers' server scripts send texts with the public `hitc_sms_api` module:

```javascript
define(['N/log', '/SuiteBundles/Bundle 349372/com.headintheclouddev.hitcsms/hitc_sms_api'], (log, hitcSms) => {
  const result = hitcSms.sendSMS({ message: 'Your order has shipped', recipientId: 1438 });
  if (!result.success) log.error('SMS not sent', result.message);
});
```

- **Options:** `message` (required, up to 1,600 characters, `|n` for a new line), and `recipientId` or `toPhone`, plus optional `phoneFieldId`, `subsidiaryId`, `fromPhone`, `transactionId` and `whatsApp`.
- **Result:** `{ success, message }`, where `message` is `Success` or the reason it wasn't sent. It never throws.
- **Several at once:** `sendSMSAsync` returns a promise. Keep only a handful in flight.
- **Server scripts only.** Each message costs the calling script 10 governance units. The send runs with the calling script's user and role, so that role needs the permissions in step 6.
- **Don't call Twilio yourself** with the configuration's credential. Only the bundle's scripts can use it, and Twilio will answer 401 with error 20003.
- **Upgrading from 1.3.10 or earlier:** scripts that posted to the Send SMS Suitelet's URL must move to `hitc_sms_api`, because the Suitelet no longer accepts requests without a login.
- **Reacting to replies:** deploy your own user event script on the SMS Message record and act on new records whose Direction is `2` (incoming). The bundle ships an example, `hitc_sms_message_ue_example.js`, in its File Cabinet folder.
- **Batches:** loop over `hitc_sms_api` in your own scheduled or map/reduce script. The bundle's **HITC Send SMS - Scheduled** script also sends a batch passed in its **JSON Input** parameter: an array of objects with `message` and either `recipient` (an entity internal ID) or `to_phone`, plus optional `phone_field`. It sends them one at a time and reschedules itself for the rest when its usage runs low.

## Upgrading to 1.3.11

- **Re-enter the Auth Token on every SMS Configuration:** paste it into Actual Auth Token again and save. Credentials saved before 1.3.11 don't allow the bundle's new scripts to use them, so until you do, replies aren't recorded and workflow, scheduled and script sends fail with Twilio error 20003.
- **Check role permissions** (step 6), since the Send SMS page now runs as the user.
- **Move custom scripts** that posted to the Send SMS Suitelet to `hitc_sms_api` (step 8).
- The Twilio webhook URL doesn't change.
