# AASHRAY Multipage Workspace Changes

- Kept the existing landing page and prototype login/signup flow.
- Each sidebar item has its own workspace route and conditional page content: Dashboard, Risk Analysis, Interactive Map, Settlements, Relocation Planner, Shelters, AI Copilot, Reports, Data Sources, and Settings.
- Dashboard is now an overview page with summary metrics, quick navigation, priority settlements, and capacity snapshot. The full interactive map appears only on the Interactive Map page.
- Sidebar navigation updates the URL hash; browser refresh and Back/Forward restore the selected workspace.
- Preserved the existing API calls and feature implementations.

## Run

```bash
npm install
npm run dev
```

The prototype uses local API endpoints at `http://localhost:3001`; start the API/server as documented in README when API-backed features are needed.

Note: A full production build was not verified in this environment because dependency installation timed out.
