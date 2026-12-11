---
description: Show your Workouter plan, remaining weekly quota, and Apple Watch registration
---

Call the `workouter` server's `get_quota` and `get_delivery_status` tools
(they are independent, so call them together). Report in two or three
lines:

- Tier, and how many workouts are left this week out of the limit.
- For a subscriber, where to manage the subscription, if `get_quota`
  returns that link.
- Whether an Apple Watch is registered for automatic delivery requests.
  For the status of one saved workout, use `get_workout_delivery_status`
  with its ID. Registration leaves Watch receipt unknown.

If either tool returns `subscription_required`, relay its message and
include `upgrade_url` only if returned. On an auth error, ask the user to
sign back in to Workouter.
