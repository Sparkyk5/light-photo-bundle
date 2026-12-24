// Light+Photo Bundle — download button wiring.
//
// The button opens a new tab and starts the download from the latest GitHub
// Release asset:
//   https://github.com/<REPO>/releases/latest/download/LightPhoto-Bundle-Setup.zip
//
// Keep the Release asset name exactly "LightPhoto-Bundle-Setup.zip" (the file
// that scripts/pack.py produces), and the link keeps working for every release.

const REPO = "Sparkyk5/light-photo-bundle";
const ASSET = "LightPhoto-Bundle-Setup.zip";

(function () {
  const configured =
    REPO.trim() !== "" &&
    REPO.indexOf("YOUR_GITHUB_USERNAME") === -1 &&
    REPO.indexOf("YOUR_REPO") === -1;

  const url = "https://github.com/" + REPO + "/releases/latest/download/" + ASSET;
  const status = document.querySelector("[data-download-status]");

  function showStatus() {
    if (!status) return;
    status.replaceChildren();
    status.hidden = false;
    if (!configured) {
      status.dataset.state = "warn";
      status.textContent =
        "Download link is not connected yet. Set the GitHub repo at the top of app.js.";
      return;
    }
    status.dataset.state = "ok";
    const text = document.createElement("span");
    text.textContent = "A new tab opened and your download should start. If nothing happened, ";
    const link = document.createElement("a");
    link.href = url;
    link.target = "_blank";
    link.rel = "noopener";
    link.textContent = "open the direct download link";
    status.append(text, link, document.createTextNode("."));
  }

  document.querySelectorAll("[data-download]").forEach(function (link) {
    if (configured) {
      link.href = url;
      link.target = "_blank";
      link.rel = "noopener";
    }
    link.addEventListener("click", function (event) {
      if (!configured) {
        event.preventDefault();
      }
      showStatus();
    });
  });
})();
