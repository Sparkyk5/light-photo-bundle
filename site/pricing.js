// PhotoForge — pricing page motion.
//
// Adds staggered scroll reveals and a soft glow that follows the pointer on the
// plan cards. Everything here is optional: without JavaScript the page looks
// the same, and with reduced motion nothing moves.

(function () {
  var root = document.documentElement;
  var canHover = window.matchMedia && window.matchMedia("(hover: hover)").matches;
  var reduceMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // Glow position for each plan card, read by pricing.css.
  if (canHover) {
    document.querySelectorAll(".plan").forEach(function (card) {
      card.addEventListener("pointermove", function (event) {
        var rect = card.getBoundingClientRect();
        var x = ((event.clientX - rect.left) / rect.width) * 100;
        var y = ((event.clientY - rect.top) / rect.height) * 100;
        card.style.setProperty("--mx", x.toFixed(1) + "%");
        card.style.setProperty("--my", y.toFixed(1) + "%");
      });
    });
  }

  if (reduceMotion || !("IntersectionObserver" in window)) return;

  function all(selector, scope) {
    return Array.prototype.slice.call((scope || document).querySelectorAll(selector));
  }

  var revealItems = [];

  // Queue a group of elements. Each one gets a small delay after the one before.
  function queue(elements, stagger, maxDelay) {
    elements.forEach(function (el, index) {
      el.classList.add("reveal");
      el.style.setProperty("--reveal-delay", Math.min(index * stagger, maxDelay) + "ms");
      revealItems.push(el);
    });
  }

  queue(all(".page-head h1"), 0, 0);
  queue(all(".page-head .lead"), 0, 0);
  queue(all(".plans .plan"), 120, 320);
  queue(all(".plans-note"), 0, 0);
  queue(all(".value-row .value-item"), 110, 280);
  all(".app-section").forEach(function (section) {
    queue(all(".app-head", section), 0, 0);
    queue(all(".app-intro", section), 0, 0);
    queue(all(".feature", section), 70, 280);
    queue(all(".app-cta", section), 0, 0);
  });
  queue(all("#pricing-faq .details-grid > div:first-child"), 0, 0);
  queue(all("#pricing-faq .faq"), 0, 0);

  function clean(el) {
    el.classList.remove("reveal", "is-visible");
    el.style.removeProperty("--reveal-delay");
  }

  var observer = new IntersectionObserver(function (entries) {
    entries.forEach(function (entry) {
      if (!entry.isIntersecting) return;
      var el = entry.target;
      observer.unobserve(el);
      el.classList.add("is-visible");

      // After the rise animation, remove the classes so hover effects work.
      var done = false;
      function finish() {
        if (done) return;
        done = true;
        clean(el);
      }
      el.addEventListener("animationend", function (event) {
        if (event.target === el) finish();
      });
      window.setTimeout(finish, 1500);
    });
  }, { rootMargin: "0px 0px -6% 0px", threshold: 0.06 });

  root.classList.add("has-reveal");
  revealItems.forEach(function (el) { observer.observe(el); });
})();
