# CoachingDesk — local UI preview

This is a responsive, interactive **design preview**, not the requested production SaaS. No authentication, backend, database, tenant isolation, payments, notifications, or Android project is implemented. Never enter real personal data. Preview records are held in memory and disappear on reload or portal switch.

## Run locally
Open index.html for a basic preview, or install Python 3 and run `python -m http.server 8080` from this folder, then visit http://localhost:8080. A local server is required for the service worker. The manifest is a starting point; installability requires suitable icons and browser support. For deployment use HTTPS.

## Files
- index.html: entry point
- src/style.css: responsive design and themes
- src/app.js: role navigation and temporary sample record interaction
- manifest.webmanifest, sw.js: preliminary offline shell
- docs/ROADMAP.md: outstanding implementation

No build step or external dependencies. This is not suitable for production or handling real student data.

## Payment architecture update
See `docs/PAYMENT-ARCHITECTURE.md` and `docs/payment-schema.sql` for the proposed platform subscription payment design and illustrative relational schema. The SQL is not a deployed migration. No live Razorpay checkout or verification endpoint is implemented. Student fee collections remain separate from platform revenue.
