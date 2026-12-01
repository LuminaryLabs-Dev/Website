import { installSessionHandlers } from './session-service-worker.mjs';

// Canonical installs use session URLs. The local worker does not need to fetch
// executable installer code from the CDN before taking control of the page.
installSessionHandlers(self, { scopePath: '/nexus-arcade/' });
