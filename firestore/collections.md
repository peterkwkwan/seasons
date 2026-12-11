# Seasons diary collections

Native Cloud Firestore, default database. Document ids replace uuids. The client does not send a `patient_id`. The path is the Firebase Auth uid. Security rules are [`firestore.rules`](../firestore.rules). Paste those rules in the console before any client is pointed at the project.

Console writes bypass the rules. That is how `clinics/AMBER` is seeded. Clients cannot create that document. Do not create patient documents by hand.

There is no Storage bucket and no Cloud Function. The report PDF stays on the phone. Sleep, steps, heart rate, diagnosis, price, and employer are not fields.

Asia/Hong_Kong is UTC+8 all year. The rules take `request.time` plus 8 hours. That is midnight at 16:00 UTC. The phone clock is not the backstop.

## `clinics/AMBER`

She can read this document and no other. She cannot list or write clinics.

| Field | Value |
| --- | --- |
| `code` | `AMBER` (same as the document id) |
| `name` | `Amber Health` |
| `region` | `Hong Kong` |
| `created_at` | timestamp (the console’s current time is fine) |

## `profiles/{uid}`

Her Google name and email. She creates and updates only her own document. There is no `role` field. The app writes this row after sign-in. A Cloud Function on user create would force the Blaze plan, so this write stays on the client.

| Field | |
| --- | --- |
| `email` | string or null |
| `display_name` | string or null, from the Google account name |
| `created_at`, `updated_at` | timestamps. `created_at` does not change |

## `enrollments/{uid}`

One document, so a second active clinic cannot exist. This prototype only creates `active`. Nothing sets `ended`. Her check-ins live in the other collection, so a later `ended` would drop clinic access and leave the diary. No rule in this prototype performs that update.

| Field | |
| --- | --- |
| `clinic_id` | `AMBER` |
| `status` | `active` (the field still allows `ended`; the rules refuse to write it) |
| `created_at` | timestamp |
| `ended_at` | null |

## `check_ins/{uid}/days/{YYYY-MM-DD}`

One document per Hong Kong day. The id is `log_date`.

| Field | |
| --- | --- |
| `log_date` | the document id, `YYYY-MM-DD` |
| `hot_flashes`, `night_sweats`, `sleep`, `mood`, `brain_fog`, `joint_pain` | `none`, `mild`, `moderate`, `severe` |
| `period` | `skip`, `none`, `spotting`, `bleeding` |
| `overall_feeling` | optional. `rough`, `low`, `okay`, `good`, `great`, or null. A day saved before this field can omit the key. |
| `note` | string or null |
| `created_at`, `updated_at` | timestamps. `created_at` does not change |

A check-in whose id is not today in Hong Kong is denied, including an update of an earlier day. A missing or unknown score is denied. Delete is denied. Another uid cannot read her profile, enrollment, or days.

`overall_feeling` is optional so a write from an older build, which does not send the key, still passes. A value outside the five words is denied. Publish [`firestore.rules`](../firestore.rules) before a build that sends `overall_feeling`. Until that publish, the previous `hasOnly` list rejects the new key and today’s save fails.
