
# AASHRAY — Habitat Safety & Relocation Intelligence MVP(1st Position)

A local hackathon prototype with a separate workspace page for each sidebar destination: Dashboard, Risk Analysis, Interactive Map, Settlements, Relocation Planner, Shelters, AI Copilot, Reports, Data Sources, and Settings. Each item switches to its own view instead of scrolling to a section in one long dashboard. Workspace pages have distinct hash routes, so direct refresh and browser back/forward navigation preserve the selected page.

## Requirements
- Node.js 20+ (Node 22 recommended)
- npm
- Internet connection for online map imagery/labels and Google Fonts

## Run on macOS
1. Extract this folder and open it in VS Code.
2. Open Terminal in the project root (the folder containing `package.json`).
3. Install dependencies:
   ```bash
   npm install
   ```
4. Start the frontend and API together:
   ```bash
   npm run dev
   ```
5. Open the **Local** address printed by Vite (usually `http://localhost:5173`; if occupied it may use `5174` or another port).
6. API health endpoint: `http://localhost:3001/api/health`.

Keep the terminal open while using the dashboard. If you have another AASHRAY copy running, stop it with `Ctrl+C` in that copy's terminal before starting this one.

## Supabase setup

The project is configured for Supabase Auth and persistent per-user records (assessments, relocation plans, and reports). Before using those actions:

1. In the Supabase dashboard for your project, open **SQL Editor** and run [supabase/schema.sql](supabase/schema.sql).
2. In **Authentication → URL Configuration**, add your local Vite URL (normally `http://localhost:5173`) as a redirect URL.
3. Keep the supplied `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY` (or `VITE_SUPABASE_PUBLISHABLE_KEY`), `SUPABASE_URL`, and `SUPABASE_ANON_KEY` values in `.env`.

The browser only receives a publishable key. The database schema enables row-level security, so users can only access records they own. Do not put a Supabase secret or service-role key in `.env` variables beginning with `VITE_`.

## Main features
- Interactive satellite-style map with settlement risk markers, candidate relocation sites, flood/landslide/both controls, and a layer legend.
- KPI cards calculated from the included sample API data.
- Search/filter across settlement names, IDs and hazard labels; the Settlements page displays the full filtered register.
- Rule-based Copilot using sample records (not a connected generative AI service).
- Risk-ranked settlements and one-click population selection for the relocation planner.
- Capacity-constrained relocation planner using the versioned API, with assignment details and unallocated demand.
- Report generation/download, per-site screening cards, source-status page and local settings page.
- Responsive layouts for laptop, tablet, and mobile.

## Separate workspace pages
- **Dashboard:** summary metrics, map, quick links and priority snapshot.
- **Risk Analysis:** run the versioned assessment API and review scored settlements.
- **Interactive Map:** larger map with street/satellite toggle and marker/layer controls.
- **Settlements:** full searchable/filterable register.
- **Relocation Planner:** calls `POST /api/v1/relocations/plan` and shows assignments plus unallocated demand.
- **Shelters:** capacity register and `POST /api/v1/sites/:id/assess` screening.
- **AI Copilot:** calls `POST /api/v1/copilot/query`.
- **Reports:** calls `POST /api/v1/reports/generate` and provides JSON download.
- **Data Sources:** provider status and refresh action.
- **Settings:** local browser preferences.

## Important limitations
- All settlement and candidate-site records are illustrative demo data, not verified real-world data.
- No official government hazard feeds or verified shelter inventory are connected. Supabase Auth and user-scoped persistence require the one-time SQL setup above.
- The map imagery and labels are online basemaps. Risk circles are illustrative markers, not official hazard polygons.
- This is a decision-support prototype, not an official hazard declaration, evacuation order, or live prediction service.

## API / diagnostics
- `GET /api/health`
- `GET /api/settlements`
- `GET /api/sites`
- `POST /api/allocate` with `{ "people": 1000 }`
- `POST /api/copilot` with `{ "question": "Who needs priority?" }`
- `GET /api/report`
- Versioned routes are documented in `API_CONTRACT.md`.

To run the API smoke test, keep `npm run dev` running and open a second terminal in this folder:
```bash
npm run test:api
```
=======
# BUILDATHON-2K26

## Twilio SMS alerts

Set server-only "'"'TWILIO_ACCOUNT_SID"'"', "'"'TWILIO_API_KEY_SID"'"', "'"'TWILIO_API_KEY_SECRET"'"', and "'"'TWILIO_FROM_NUMBER"'"' in .env using newly rotated credentials and a Twilio sender you own. Restart 
pm run dev; use Settings → SMS alerts. Numbers must be in E.164 format. Trial accounts can only message verified destination numbers. Never place Twilio credentials in VITE_ variables.
