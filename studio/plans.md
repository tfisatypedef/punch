# Migration & Architectural Execution Plan (`plans.md`)

## Overview
This document consolidates the full-stack web migration, architectural execution plan, and Google AI Studio compliance details for **Punch**, a live streaming client for Kick built with React, TypeScript, Tailwind CSS, and Vite.

---

## 1. Google AI Studio Compliance & Platform Integration

### Metadata Manifest (`metadata.json`)
- **App Identification**: Defined non-generic application title ("Punch - Kick Live Streaming Client") and descriptive application summary.
- **Platform Capabilities**: Declared `"majorCapabilities": ["MAJOR_CAPABILITY_SERVER_SIDE_GEMINI_API"]` in adherence to AI Studio environment specifications.
- **Frame Permissions**: Maintained explicit `requestFramePermissions` array configuration.
- **Clean Configuration**: Guaranteed no sensitive API credentials or internal environment variables are exposed in `metadata.json`.

### Networking & Port Binding Architecture
- **Port Constraints**: Configured explicit `0.0.0.0:3000` binding across `package.json` (`dev` and `preview` scripts) and `vite.config.ts`.
- **Ingress Proxy Handling**: Guaranteed full compatibility with AI Studio's single-port (`3000`) NGINX reverse proxy infrastructure.
- **Allowed Hosts**: Enabled `allowedHosts: true` in Vite server options to prevent host-header security blocking in Cloud Run containers.

### Production Build & Deployment Pipeline
- **SPA Architecture**: Built as a client-side Single Page Application producing compiled static artifacts in `dist/` via `npm run build`.
- **Zero-Config Deployment**: Omitted unnecessary custom start scripts for client SPAs, allowing the platform to automatically serve static build artifacts during Cloud Run deployment and sharing.

### Security & Environment Declarations
- **Environment Schema**: Created `.env.example` declaring required runtime variables (`PORT=3000`).
- **No In-App Key Input UI**: Strictly avoided custom UI input forms or modals for secret keys, delegating secret management entirely to platform controls.

### Sandboxed iFrame & Responsive Compatibility
- **Modal & Interaction Safety**: Used non-blocking UI notifications for share links and actions to avoid breaking inside cross-origin preview iframes.
- **Fluid & Accessible Layouts**: Designed flexible max-width container bounds (`max-w-[1600px] mx-auto`) with mobile bottom navigation bars and 44px+ touch targets.

---

## 2. Framework & Architectural Setup

- **Web Migration**: Converted the legacy Flutter/Dart project layout into a full-stack web application powered by React 18+, TypeScript, Tailwind CSS, and Vite.
- **Tooling Manifests**: Configured `package.json`, `vite.config.ts`, `tsconfig.json`, `index.html`, `metadata.json`, and `.env.example`.
- **Kick Visual Identity**: Implemented Kick's signature dark slate background (`#0b0e14`), neon green accent (`#53fc18`), glowing badges, custom dark scrollbars, and high-contrast typography.

---

## 3. Core Components & Application Modules

- **Navbar (`src/components/Navbar.tsx`)**:
  - Brand identity header featuring an animated "LIVE PROXY" badge.
  - Global search bar filtering streams by streamer handle, title, category, or tag.
  - Navigation tab links for Home, Browse, and Following views.

- **Sidebar (`src/components/Sidebar.tsx`)**:
  - Collapsible navigation panel with smooth animation transitions.
  - Real-time followed and recommended stream listings with live viewer counts and pulse status indicators.
  - Quick category shortcuts with color-coded theme dots.

- **Featured Hero Banner (`src/components/FeaturedHero.tsx`)**:
  - High-impact hero card highlighting top featured streams with live thumbnail backdrops, category tags, viewer counts, and instant playback triggers.

- **Live Stream Cards (`src/components/LiveCard.tsx`)**:
  - Responsive thumbnail cards with hover play overlays, streamer avatars, category badges, viewer counts, and channel tags.

- **Home Dashboard (`src/components/HomeScreen.tsx`)**:
  - Main landing view integrating the featured hero, top live categories horizontal carousel, and recommended live streams grid.

- **Browse Hub (`src/components/BrowseScreen.tsx`)**:
  - Segmented sub-tab toggle for "Livestreams" and "Categories".
  - Filter pill carousel and viewer sorting options (Viewers High-to-Low, Low-to-High, Alphabetical).
  - High-resolution category cards featuring total viewer counts and active streamer stats.

- **Following Hub (`src/components/FollowingScreen.tsx`)**:
  - Dedicated section displaying live streams from channels the user follows.
  - Creator discovery grid with interactive follow/unfollow toggle actions.

- **Interactive Stream Player & Live Chat (`src/components/StreamPlayerModal.tsx`)**:
  - Fullscreen video stream modal with custom media controls (play/pause, volume slider, mute toggle, stream quality picker, fullscreen mode).
  - Dynamic live viewer counter simulating real-time viewer fluctuations.
  - Streamer channel info panel featuring follower counts, verified badges, bio text, tags, follow toggle, and share link.
  - Live chat window with simulated real-time messages, user badges (SUB, MOD, VIP), autoscroll behavior, and message sending capability.

---

## 4. State Management & Data Pipeline

- **Type Definitions (`src/types.ts`)**: Centralized interfaces for streams, categories, chat messages, and navigation state.
- **Mock Data Engine (`src/data/mockData.ts`)**: Rich simulated dataset of top Kick channels, stream metadata, category banners, and chat message pools.
- **App State (`src/App.tsx`)**: Central state management connecting global search queries, category filters, followed streamer IDs, and stream player modal triggers.

---

## 5. Verification

- Verified successful application build (`compile_applet`).
- Verified dev server initialization and binding to `http://0.0.0.0:3000`.
