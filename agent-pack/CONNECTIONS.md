# CONNECTIONS.md

The map of your doors. Every service your assistant is linked to,
what each link can touch, and how to add a new one.

## The rule

Your assistant never clicks Allow for you. You open each door once,
with your own approval, on the provider's own screen. The link stays.
The agent walks through it when the work needs it. That is the whole
mechanism — it is called OAuth, and it is the same for every service
below.

## Your links

| Service | What it can touch | Linked? | How to add |
| --- | --- | --- | --- |
| _EXAMPLE: Email_ | _EXAMPLE: read, search, send with approval_ | _EXAMPLE: yes_ | _EXAMPLE: connect flow in Settings_ |
| _EXAMPLE: Calendar_ | _EXAMPLE: read events, schedule with approval_ | _EXAMPLE: yes_ | _EXAMPLE: connect flow in Settings_ |
| _EXAMPLE: Photo library_ | _EXAMPLE: read photos_ | _EXAMPLE: no_ | _EXAMPLE: connect flow in Settings_ |

Fill in your own rows. Keep this file current: when a link is added
or removed, update it here, so the map stays true.

## Adding a service Muse does not bundle

If the service you want has no built-in connector, there is still a
path: a custom connector built on the service's API, with its
credential kept in secure storage. That is "add the website to the
agent." Ask your assistant about a custom connector for that service.

## Removing a link

Remove a link at the provider (its account settings) or through the
assistant's disconnect flow. When a link is removed, update this file
and stop any scheduled work that depended on it.

## What never happens

- No agent clicks Allow on your behalf.
- No credential or token is passed between agents.
- No link is added silently. Every new door is opened by you, on purpose.
