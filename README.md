# two-of-us

![HTML5](https://img.shields.io/badge/HTML5-Single%20File%20SPA-E34F26?style=flat-square&logo=html5&logoColor=white)
![Tailwind CSS](https://img.shields.io/badge/Tailwind%20CSS-3.4-06B6D4?style=flat-square&logo=tailwindcss&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Realtime%20%26%20Postgres-3ECF8E?style=flat-square&logo=supabase&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)

> **Real-time private collaboration & media sharing web app powered by Supabase Realtime, featuring zero-cookie RAM-only sessions and server-verified access.**

A lightweight, zero-install web application combining a functional public reference portal (searchable formulas, live calculators, and interactive quiz) with an integrated private real-time space for two.

Built as a single self-contained frontend with **zero persistent browser storage** (`localStorage` / cookies disabled), **server-side RPC passcode verification**, and **live WebSocket presence tracking**.

## Key Features

- **Functional Study Portal (Public View)**
  - Filterable Diploma Applied Physics formula reference across Mechanics, Matter, Waves & Optics, Electricity, and Modern Physics.
  - Real-time Ohm's Law (`V = I × R`, Power) and Kinetic Energy (`KE = ½mv²`) calculators.
  - Interactive 5-question MCQ practice quiz with instant answer feedback and scoring.
- **Zero-Login, Server-Verified Access Gate**
  - Dual role-based passcode verification executed via a PostgreSQL `SECURITY DEFINER` RPC function (`verify_unlock_code`), keeping passcodes completely out of client-side code.
  - Session state exists strictly in RAM — refreshing or closing the tab resets instantly to the default view.
- **Real-Time Collaboration Workspace**
  - **Live Presence & Activity Tracking:** Uses Supabase Realtime **Presence** and **Broadcast** channels to sync `Online`, `Away`, `Offline`, `Last seen` timestamps, live activity (`Watching reels`, `In chat`, `Viewing memes`), and real-time typing indicators.
  - **Instant Messaging with Media:** Optimistic UI updates with PostgreSQL persistence, message reactions, camera/gallery image upload to Supabase Storage, and a lightweight 4-second polling fallback for unstable mobile networks.
  - **Shared Media & Short-Video Feed:** Native HTML5 `<video>` playback for MP4/WebM uploads and direct links, plus `youtube-nocookie.com` embeds with fallback links.
  - **One-Tap Workspace Lock:** Pressing `Esc` or clicking the lock button immediately pauses media, untracks WebSocket presence, updates `last_seen`, and clears in-memory state.

## Architecture

```mermaid
flowchart LR
  A["Browser (Single-Page HTML/JS)"] -->|"RPC: verify_unlock_code"| B["Supabase Postgres (RLS)"]
  A -->|"WebSocket Presence & Broadcast"| C["Supabase Realtime"]
  A -->|"Upload / Public URL"| D["Supabase Storage (hub-media)"]
  C -->|"Live Updates"| A
```

## Tech Stack

- **Frontend:** Vanilla JavaScript (ES6+), HTML5, Tailwind CSS, Lucide Icons
- **Backend / Database:** Supabase (PostgreSQL, Row-Level Security, RPC Functions)
- **Realtime:** Supabase Realtime (`presence`, `broadcast`, `postgres_changes`)
- **Storage:** Supabase Storage (media bucket for images and short video clips)
- **Hosting:** Static hosting on Netlify / Cloudflare Pages

## Quick Start

1. **Create a Supabase Project**
   - Sign up at [supabase.com](https://supabase.com) and create a free project.
2. **Run the Database Schema**
   - Open **SQL Editor → New Query**.
   - Paste the contents of [`supabase/schema.sql`](supabase/schema.sql).
   - Replace the example codes (`'1111'` and `'2222'`) with your own private codes and click **Run**.
3. **Configure the Frontend**
   - Open `index.html` and replace:
     ```js
     const SUPABASE_URL = 'https://YOUR_PROJECT_ID.supabase.co';
     const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_PUBLISHABLE_KEY';
     ```
   - Find both values in **Supabase Dashboard → Project Settings → API Keys / Data API**.
4. **Deploy**
   - Drag and drop `index.html` onto **Netlify Drop** or **Cloudflare Pages** (Direct Upload) for instant HTTPS hosting.

## Security Notes

- **Never commit real credentials:** This repository intentionally uses placeholder values in `index.html` and `supabase/schema.sql`.
- **No client-side secrets:** Unlock codes are stored only in `public.secret_codes` with RLS enabled and no public `SELECT` policy; clients can only call the `verify_unlock_code` RPC.
- **No persistent browser storage:** Authentication is disabled (`persistSession: false`) and no cookies or `localStorage` entries are created.

## License

Licensed under the [MIT License](LICENSE).
