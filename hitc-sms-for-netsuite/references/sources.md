# Sources

Read this when someone asks where a statement comes from, or before stating a detail you're unsure of. Checked November 2026.

- **Product behaviour** (what the bundle's records, scripts and pages do) comes from HITC SMS Integration 1.3.11 itself, which HITC publishes, and from the **HITC SMS Documentation.pdf** that ships with the bundle (the copy checked was for 1.3.10). If the bundle in the account behaves differently, trust the account, check the installed version, and say there's a discrepancy.
- **NetSuite facts** come from Oracle's documentation and **Twilio facts** from Twilio's, linked below. Both change over time. If a page conflicts with what the user sees, trust what they see.

## NetSuite (Oracle)

- **Installing a bundle** (Customization > SuiteBundler > Search & Install Bundles): https://docs.oracle.com/en/cloud/saas/netsuite/ns-online-help/section_N3395142.html
- **Custom record permission model** ("only users logging in with a role with permission granted to the custom record type can access it"; set on the role's Permissions > Lists subtab): https://docs.oracle.com/en/cloud/saas/netsuite/ns-online-help/bridgehead_N2879432.html
- **Suitelets available without login** (how the Receive SMS Suitelet's External URL works): https://docs.oracle.com/en/cloud/saas/netsuite/ns-online-help/chapter_N2997713.html
- **Workflow action scripts and their deployments**: https://docs.oracle.com/en/cloud/saas/netsuite/ns-online-help/section_158378266601.html
- **Scheduled script deployments** (Status: Scheduled, Not Scheduled; recurring schedules): https://docs.oracle.com/en/cloud/saas/netsuite/ns-online-help/section_1508948655.html

## Twilio

- **Free trial limits** (verified recipients only, sign-up country only, no custom message bodies): https://www.twilio.com/docs/usage/trials
- **Message length and segments** (160 GSM-7 / 70 UCS-2 characters; 153 / 67 per segment when split; up to 1,600 characters): https://www.twilio.com/docs/glossary/what-sms-character-limit
- **Opt-out keywords** (STOP, STOPALL, UNSUBSCRIBE, CANCEL, END, REVOKE, OPTOUT, QUIT; START, YES, UNSTOP to opt back in; error 21610): https://support.twilio.com/hc/en-us/articles/223134027-Twilio-Support-for-Opt-Out-Keywords-SMS-STOP-Filtering
- **Message status values** (queued, accepted, sending, sent, delivered, undelivered, failed, read, receiving, received…): https://www.twilio.com/docs/messaging/api/message-resource#message-status-values
- **Incoming message webhooks** (the URL and HTTP method set on the number or Messaging Service): https://www.twilio.com/docs/messaging/guides/webhook-request
- **Link shortening** (needs a Messaging Service and the `ShortenUrls` parameter): https://www.twilio.com/docs/messaging/features/link-shortening
- **WhatsApp 24-hour window and templates**: https://www.twilio.com/docs/whatsapp/key-concepts and error 63016: https://www.twilio.com/docs/api/errors/63016
- **US A2P 10DLC** (error 30034, unregistered numbers blocked): https://www.twilio.com/docs/api/errors/30034 and https://support.twilio.com/hc/en-us/articles/14910496447771-Shutdown-of-Unregistered-10DLC-Messaging
- **Trial and unverified numbers** (error 21608): https://www.twilio.com/docs/api/errors/21608
- **All error codes** (20003, 21211, 21408, 21614, 30003, 30005, 30006, 30007 and the rest): https://www.twilio.com/docs/api/errors
