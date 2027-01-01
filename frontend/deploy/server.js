// Tiny static server used by Azure App Service (Linux, Node) to serve the built Angular app.
const express = require('express');
const fs = require('fs');
const path = require('path');

const app = express();
const port = process.env.PORT || 8080;

// In the deployed artifact the built app sits in ./dist/...; when run from the repo it is one level up.
const browserDir = [
  path.join(__dirname, 'dist', 'devops-lab-web', 'browser'),
  path.join(__dirname, '..', 'dist', 'devops-lab-web', 'browser'),
].find((dir) => fs.existsSync(dir));

if (!browserDir) {
  console.error('Angular build output not found. Run "npm run build" in frontend/ first.');
  process.exit(1);
}

app.get('/healthz', (_req, res) => res.status(200).send('ok'));

// Fingerprinted files (JS/CSS) can be cached aggressively; index.html must always be fresh.
app.use(
  express.static(browserDir, {
    index: false,
    setHeaders(res, filePath) {
      if (filePath.endsWith('index.html')) {
        res.setHeader('Cache-Control', 'no-cache');
      } else {
        res.setHeader('Cache-Control', 'public, max-age=31536000, immutable');
      }
    },
  }),
);

// SPA fallback: any other route serves index.html so Angular routing works on refresh.
app.use((_req, res) => {
  res.setHeader('Cache-Control', 'no-cache');
  res.sendFile(path.join(browserDir, 'index.html'));
});

app.listen(port, () => {
  console.log(`Serving ${browserDir} on http://localhost:${port}`);
});
