// Signale dans le menu la page affichée. L'adresse d'un dossier désigne son fichier index.html.
const current = location.pathname.replace(/\/$/, "/index.html");

for (const link of document.querySelectorAll("nav a")) {
  if (link.pathname === current) {
    link.setAttribute("aria-current", "page");
  }
}
