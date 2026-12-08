// The only file that needs editing to change who may sign in.
// clientId  = Entra app registration > Overview > Application (client) ID
// tenantId  = Entra app registration > Overview > Directory (tenant) ID
// These are public identifiers, not secrets - it is fine that anyone can read them.
// This is the same Entra app registration as Axis Variations, so this site's address
// (with /redirect.html on the end) must be listed under its "Single-page application"
// redirect URIs.
window.APP_CONFIG = {
  appName: "Hydraulic Tuning Plan",
  clientId: "7485bf02-3fbf-478b-a4d0-05ddcc3b1c1e",
  tenantId: "e52a9a87-78f1-4048-b915-d974ad3d98ac",
  // false = no Microsoft sign-in (and so no per-person permissions): everyone who
  // can open the site sees everything. Keep true on the deployed site.
  signIn: true,
};
