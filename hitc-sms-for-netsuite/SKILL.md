---
name: hitc-sms-for-netsuite
description: Set up, troubleshoot and use HITC SMS Integration (SMS for NetSuite), the Head in the Cloud bundle that sends and receives SMS and WhatsApp messages in NetSuite through Twilio. Use it when an administrator asks about installing or configuring it (SMS Configuration records, the Twilio Account SID and Auth Token, the incoming-message webhook, workflow actions, the Status Sync script, hitc_sms_api), or about errors such as texts not arriving, replies not appearing, statuses stuck on queued or accepted, Twilio error codes, or "No SMS Configuration found". Also use it when a user wants help with everyday texting in NetSuite (sending a text from a customer or transaction, the Send SMS conversation page, templates and ${field} merge tags, finding unanswered replies, delivery status, STOP opt-outs, WhatsApp's 24-hour window, message length and segments), even if they don't name the bundle.
license: MIT
compatibility: Works with any Agent Skills-compatible assistant. No tools are required. With a NetSuite AI Connector (MCP), run the read-only queries in scripts/. The bundle has no AI tool for sending texts, so never try to send one through the connector.
metadata:
  author: Head in the Cloud Development
  version: "0.1.0"
  product-version: "1.3.11"
  audience: netsuite-administrators, netsuite-users
  homepage: https://github.com/headintheclouddev/hitc-netsuite-agent-skills
---

# HITC SMS Integration (SMS for NetSuite)

HITC SMS Integration is a NetSuite bundle (bundle ID 349372, app ID `com.headintheclouddev.hitcsms`) from Head in the Cloud Development (HITC). It sends SMS and WhatsApp messages from NetSuite through the customer's own **Twilio** account, records every message as an **SMS Message** record, and records replies against the right customer, contact or employee.

This skill covers version **1.3.11**. It helps two kinds of people:

- **Administrators** setting it up or fixing it: read `references/setup.md` and `references/troubleshooting.md`.
- **Everyday users** sending texts and handling replies: read `references/everyday-use.md`.

If you can't tell which the person is, ask what they're trying to do. Don't make a user wade through setup detail.

> This skill is published by HITC, the maker of HITC SMS Integration. It describes HITC's own product. Facts about NetSuite come from Oracle's documentation and facts about Twilio from Twilio's documentation, both listed in `references/sources.md`.

## Ground rules

1. **You can't send texts.** The bundle has no AI tool for sending messages, and the NetSuite AI Connector can't run its scripts. When someone wants to send a text, give them the steps on the Send SMS page (see `references/everyday-use.md`). You can help write the message.
2. **Never create SMS Message records to "send" a text.** Creating one sends nothing. It only adds a false entry to the conversation history.
3. **Read-only by default.** Don't edit SMS Configurations, script deployments, workflows or roles. Recommend the change and let an administrator make it. Only tick **Processed** on messages, or change any other record, if the person explicitly asks you to and your tools allow it.
4. **Never ask for the Twilio Auth Token**, and don't repeat one if someone pastes it. It belongs only in the **Actual Auth Token** field on the SMS Configuration record. If one is shared in a chat, tell them to rotate it in the Twilio Console.
5. **Look before you diagnose.** With a connector, run the queries in `scripts/` (all read-only) before guessing at the setup. Without one, ask for screenshots or the specific field values.
6. **Messages are private customer communications.** Quote or summarise only what the task needs.
7. **Don't invent settings or behaviour.** If this skill doesn't explain something, say so, and suggest HITC support: gurus@headintheclouddev.com.

## How it fits together

| Part | What it does |
|---|---|
| **HITC SMS Configuration** (custom record, Setup > Integration > SMS Configuration) | One per subsidiary: Twilio Account SID, Auth Token (stored as a credential GUID), default From number, which entity phone field to text, and options such as WhatsApp. |
| **SMS Message** (custom record) | One per message, in or out. Shown on the entity's and transaction's **Communication** subtab. |
| **SMS Template** (custom record) | Reusable message text with `${fieldid}` merge tags, offered on the Send SMS page. |
| **HITC Send SMS Suitelet** | The **Send SMS** page: a conversation view (new in 1.3.11), plus the older form via **Classic form**. Runs as the user's own role. |
| **HITC Receive SMS Suitelet** | Twilio's incoming-message webhook. Available without login. Verifies each message with Twilio's API before recording it, then sends the configured auto-reply. |
| **HITC Send SMS Workflow Action** | Sends a text from a workflow, such as when an order ships. |
| **HITC Send SMS - RESTlet** and `hitc_sms_api` | How customers' own scripts send texts (1.3.11). |
| **HITC Send SMS - Scheduled** | Sends a batch of messages passed in as JSON. |
| **HITC SMS Status Sync** (scheduled script) | Updates Delivery Status from Twilio. **Ships Not Scheduled**, so statuses don't update until an administrator schedules it. |
| **SMS Messages to Process** (saved search) | Incoming messages waiting for someone to deal with them. |

**Which configuration is used:** a send uses the active SMS Configuration for the subsidiary it's given. If none is given, it uses the recipient's primary subsidiary, then the subsidiary of the user (or script) doing the sending. An incoming message uses the configuration whose Twilio Account SID matches. Keep **one active configuration per subsidiary**; if several match, the first one found is used.

## Phone numbers

The bundle converts numbers to the international (E.164) format Twilio needs, such as `+447700900123`. A national number like `07700 900123` is read using the recipient's default billing address country, then their subsidiary's country, then the company's. If the number can't be converted without guessing (for example a UK mobile number on a US customer), the send is refused rather than risk texting a stranger. The fix is to **store phone numbers in international format**, starting with `+` and the country code. The PDF that ships with the bundle also recommends choosing one phone field (Phone or Mobile Phone) for texting and keeping it clean.

## Reading SMS data (with a connector)

Run these with your SuiteQL tool and read the results before answering. Each file says what to replace, if anything. They run with your connector role's permissions, so an error or empty result may mean the role can't see the records, not that there are none.

- `scripts/list-sms-configurations.sql`: every SMS Configuration and its key settings (the Account SID is masked, and the Auth Token only shows as set or missing).
- `scripts/list-sms-script-deployments.sql`: the bundle's script deployments and their status.
- `scripts/message-status-summary.sql`: counts of messages by direction and Delivery Status over the last 30 days.
- `scripts/unprocessed-replies.sql`: incoming messages nobody has marked Processed.
- `scripts/conversation-with-entity.sql`: the latest messages with one customer, contact or employee.
- `scripts/failed-messages.sql`: recent outgoing messages Twilio reported as failed or undelivered.

Useful field facts:

- Direction (`custrecord_hitc_sms_message_direction`): `1` = Outgoing from NetSuite, `2` = Incoming to NetSuite.
- Delivery Status (`custrecord_hitc_sms_message_status`) is Twilio's status as text. Outgoing messages start as `queued` or `accepted`, then become `sent`, `delivered`, `undelivered` or `failed` once Status Sync runs. Incoming messages show `received` or `receiving`; both mean it arrived. Records created before 1.3.10 have no status.
- Checkboxes come back as `T` or `F`; a blank checkbox behaves as `F`.
- The message text can be empty for a picture message (MMS). The images are attached to the record and saved in the configuration's MMS folder.

## Getting help from HITC

If the problem is in the bundle itself, or this skill doesn't cover it, contact Head in the Cloud Development support at gurus@headintheclouddev.com (business hours 8:00 am to 5:00 pm Pacific; usual response within two business days). Include the bundle version, the SMS Message record ID or time of the problem, and any error text. For Twilio account issues (billing, number registration, carrier filtering), the customer's Twilio support is the right place.
