// PhotoForge — demo checkout page.
//
// This form is only for show. It sends, saves and processes nothing.
// Card fields stay in the browser, and the values are cleared after submit.

const PLANS = {
  bundle: {
    name: "PhotoForge Bundle",
    meta: "LightCraft 0.23.0 + PhotoCraft 0.24.6 · 1 Mac",
    price: 99,
    icons: ["assets/lightcraft.png", "assets/photocraft.png"],
    includes: [
      "LightCraft 0.23.0 and PhotoCraft 0.24.6",
      "One installer, one license code",
      "Universal: Apple silicon and Intel",
      "Works offline · no subscription",
    ],
  },
  lightcraft: {
    name: "LightCraft",
    meta: "RAW photo editor and library · 1 Mac",
    price: 49,
    icons: ["assets/lightcraft.png"],
    includes: [
      "LightCraft 0.23.0 for macOS",
      "Universal: Apple silicon and Intel",
      "Works offline · no subscription",
    ],
  },
  photocraft: {
    name: "PhotoCraft",
    meta: "Layered image editor with real PSD files · 1 Mac",
    price: 69,
    icons: ["assets/photocraft.png"],
    includes: [
      "PhotoCraft 0.24.6 for macOS",
      "Universal: Apple silicon and Intel",
      "Works offline · no subscription",
    ],
  },
};

(function () {
  const params = new URLSearchParams(window.location.search);
  const plan = PLANS[params.get("plan")] || PLANS.bundle;
  const priceText = "$" + plan.price;

  // Order summary
  const icons = document.getElementById("summary-icons");
  plan.icons.forEach(function (src) {
    const img = document.createElement("img");
    img.src = src;
    img.width = 44;
    img.height = 44;
    img.alt = "";
    icons.append(img);
  });
  document.getElementById("summary-name").textContent = plan.name;
  document.getElementById("summary-meta").textContent = plan.meta;
  document.getElementById("summary-subtotal").textContent = priceText + ".00";
  document.getElementById("summary-total").textContent = priceText + ".00";
  const list = document.getElementById("summary-list");
  plan.includes.forEach(function (line) {
    const li = document.createElement("li");
    li.textContent = line;
    list.append(li);
  });

  const form = document.getElementById("pay-form");
  const payBtn = document.getElementById("pay-btn");
  const error = document.getElementById("pay-error");
  const grid = document.getElementById("checkout-grid");
  const done = document.getElementById("checkout-done");
  const cardNumber = document.getElementById("card-number");
  const cardExp = document.getElementById("card-exp");
  const cardCvc = document.getElementById("card-cvc");
  payBtn.textContent = "Pay " + priceText;

  // Input formatting so the form feels real
  cardNumber.addEventListener("input", function () {
    const digits = cardNumber.value.replace(/\D/g, "").slice(0, 16);
    cardNumber.value = digits.replace(/(.{4})/g, "$1 ").trim();
  });
  cardExp.addEventListener("input", function () {
    let digits = cardExp.value.replace(/\D/g, "").slice(0, 4);
    if (digits.length >= 3) digits = digits.slice(0, 2) + "/" + digits.slice(2);
    cardExp.value = digits;
  });
  cardCvc.addEventListener("input", function () {
    cardCvc.value = cardCvc.value.replace(/\D/g, "").slice(0, 4);
  });

  function valid() {
    const email = document.getElementById("email").value.trim();
    const name = document.getElementById("card-name").value.trim();
    const digits = cardNumber.value.replace(/\D/g, "");
    const exp = cardExp.value;
    const cvc = cardCvc.value;
    if (!/^\S+@\S+\.\S+$/.test(email)) return false;
    if (name.length < 2) return false;
    if (digits.length !== 16) return false;
    if (!/^(0[1-9]|1[0-2])\/\d{2}$/.test(exp)) return false;
    if (!/^\d{3,4}$/.test(cvc)) return false;
    return true;
  }

  form.addEventListener("submit", function (event) {
    event.preventDefault();
    if (!valid()) {
      error.hidden = false;
      return;
    }
    error.hidden = true;
    payBtn.disabled = true;
    payBtn.textContent = "Processing…";

    // Short pause so the button feels real, then show the honest notice.
    window.setTimeout(function () {
      form.reset();
      grid.hidden = true;
      done.hidden = false;
      document.getElementById("done-plan").textContent =
        "To get a license code for " + plan.name + ", contact the person who gave you this link.";
      window.scrollTo({ top: 0, behavior: "smooth" });
    }, 1100);
  });
})();
