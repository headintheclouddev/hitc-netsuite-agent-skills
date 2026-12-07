# Everyday texting with HITC SMS Integration (for users)

Read this when someone wants help sending texts, handling replies or writing messages in NetSuite. Speak plainly: these are sales, service and operations people, not administrators. If something needs an administrator (permissions, configuration, automation), say so and point them to their NetSuite administrator.

Remember: **you can't send the text for them.** Help them get to the right page and write the message. Don't create SMS Message records to send one.

## Sending a text

**From a customer, contact, employee, vendor or transaction** (the easiest way):

1. Open the record and go to the **Communication** subtab.
2. In the **SMS Messages** sublist, click **New SMS Message**.
3. The **Send SMS** page opens with that person already chosen, and the transaction linked if you started from one.

You can also open the Send SMS page directly (for example by creating a new SMS Message from the SMS Messages list, which opens the same page) and search for someone in the **To** box by name, or type a phone number.

On the Send SMS page (version 1.3.11):

- **The conversation** with that person shows newest at the bottom, with **Load earlier messages** at the top. New replies and delivery updates appear by themselves while the page is open. Times are shown in your NetSuite time zone preference.
- **Send to** lists the person's phone numbers. Pick one, or choose **Another number** and type it.
- **Write the message** in the box at the bottom. The counter shows the length and how many SMS segments it will use (see below). Press **Send SMS**, or **Ctrl + Enter** (**⌘ + Enter** on a Mac).
- **Templates** drops in a saved message (see below).
- **Advanced options** (collapsed): **Send by WhatsApp**, a different **From number**, and a **Phone field override** to text a different phone field on the person's record.
- **Linked transaction** shows the transaction the text will be filed against.
- If a send fails, the reason appears under the message box in plain language. A message that failed after sending shows **Edit and resend**, which puts it back in the box to fix.
- **Help** and **Use the classic Send SMS form** are at the bottom of the side panel.

New lines: press Enter in the message box. In workflows and templates, `|n` also becomes a new line.

## Templates and merge tags

Templates are **SMS Template** records with a name and message text. Anyone with permission can create them; ask an administrator if you can't.

- `${fieldid}` tags fill in values from the record you're texting about, for example `Hi ${firstname}, your order ${tranid} has shipped.`
- On the Send SMS page, tags are filled in from the **linked transaction first, then the person's record**. Use NetSuite field IDs (`firstname`, `tranid`, `shipdate`), not labels. For list and select fields, the displayed text is used.
- If a tag has no value for this person, the page tells you which one ("Couldn't fill in ${…}") and won't send until you edit or remove it, so nobody gets "Hi ,".

When helping someone write a template: keep it short, put the important information first, identify the business (the recipient may not have the number saved), and keep it to one segment where possible.

## Length, segments and cost

Twilio bills SMS by **segment**:

- **Plain text** (letters, numbers and common punctuation, called GSM-7): up to 160 characters in one segment, or 153 per segment once it's split.
- **Unicode** (emoji, curly quotes, long dashes, many accented and non-Latin characters): up to 70 characters in one segment, or 67 per segment.

One emoji or curly quote switches the **whole** message to Unicode and can double its cost. The Send SMS page counts segments and, when text pasted from Word or Outlook brings curly quotes or long dashes, offers **Replace them**. The longest message Twilio accepts is 1,600 characters; longer text is cut off.

## Replies

- Replies appear in the conversation on the Send SMS page and in the **SMS Messages** sublist on the person's record. They aren't linked to a transaction, even when your text was, so they don't show on the transaction.
- **Who a reply is filed under:** the person most recently texted at that number from NetSuite. If several records share a number (say a husband and wife, or a company switchboard), the reply goes to whoever was texted last, so check before acting on it.
- **Processed** is a checkbox on each SMS Message for "someone has dealt with this". Tick it when you've handled a reply. The **SMS Messages to Process** saved search lists the ones still waiting.
- Picture messages: the images are attached to the SMS Message record.
- The sender automatically gets the company's standard reply (set by your administrator) for every message they send in.

## Delivery status

The latest message you sent shows its status, and failed messages always do:

| Status | Meaning |
|---|---|
| Queued (`accepted`, `queued`) | Twilio has it and is sending it. |
| Sent | Handed to the mobile carrier. |
| Delivered | The carrier confirmed it reached the phone. |
| Not delivered (`undelivered`) / Failed | It didn't arrive. The reason is in Twilio's logs; ask your administrator. |
| Read | WhatsApp only. |

Statuses only update if your administrator has scheduled the **HITC SMS Status Sync** script, and it catches up once a day for the previous day's messages. So a text you sent today normally still shows **Queued**. That's expected; it doesn't mean it failed.

## STOP and opting out

If someone replies **STOP** (or STOPALL, UNSUBSCRIBE, CANCEL, END, QUIT, REVOKE or OPTOUT), Twilio stops all texts to them from that number until they reply **START** (or YES or UNSTOP). The Send SMS page shows a warning when their latest reply was STOP. Respect it: don't try another number or channel to get around it. Whether you have consent to text someone in the first place is your company's responsibility; don't give legal advice about it.

## WhatsApp

If your company sends by WhatsApp (always, or by ticking **Send by WhatsApp**), WhatsApp only allows free-text messages within **24 hours** of the person's last message to you. After that, WhatsApp requires a pre-approved template, which this bundle doesn't send, so the message fails (Twilio error 63016). The Send SMS page shows how long is left in the window. Outside it, wait for them to message you, or use SMS or another channel.

## Automatic texts

Texts can go out automatically, for example when an order ships or an appointment is booked, using a workflow or a script. That's set up by an administrator (see `setup.md`, step 7). If someone asks for one, help them describe the trigger, who gets the text, and the wording with merge tags, then pass it to their administrator.

## What an AI assistant can do with a NetSuite connector

| Request | What to do |
|---|---|
| "Which replies haven't been dealt with?" | Run `scripts/unprocessed-replies.sql` and summarise who, when and what they need. |
| "Show me my texts with Acme" | Find the record's internal ID, then run `scripts/conversation-with-entity.sql`. |
| "Did my text to Jo arrive?" / "Why did it fail?" | Look at the message's Delivery Status (from the conversation query) or run `scripts/failed-messages.sql`. Explain the status, and remember statuses only update once a day. |
| "Write a reminder text / template" | Draft it, with merge tags where useful, and give the character and segment count. |
| "Text Jo for me" | You can't send texts. Give the steps above, and offer to write the message. |
| "Mark that reply as processed" | Only if they've clearly asked and your tools can edit records; otherwise tell them to tick **Processed** on the record. |
