(function SystemThemeLiveSync() {
  const STYLE_ID = "system-theme-live-colors";
  let lastCss = "";

  function applyCss(css) {
    // 1. Apply every --spice-* variable directly as inline styles on <html>
    //    (inline styles always outrank <link href="colors.css"> in <body>)
    const root = document.documentElement;
    const varRegex = /(--spice-[a-z0-9-]+)\s*:\s*([^;]+);/gi;
    let match;
    let count = 0;
    while ((match = varRegex.exec(css)) !== null) {
      root.style.setProperty(match[1], match[2].trim());
      count++;
    }
    if (count === 0) return;

    // 2. Also keep an updated <style> appended to <body> (after colors.css)
    let el = document.getElementById(STYLE_ID);
    if (!el) {
      el = document.createElement("style");
      el.id = STYLE_ID;
      (document.body || document.head).appendChild(el);
    } else if (document.body && el.parentNode !== document.body) {
      document.body.appendChild(el);
    }
    el.textContent = css;
  }

  async function fetchFreshColors() {
    const urls = ["/colors.css", `/colors.css?t=${Date.now()}`];
    for (const url of urls) {
      try {
        const res = await fetch(url, {
          cache: "reload",
          headers: { "Cache-Control": "no-cache" },
        });
        if (res.ok) {
          const text = await res.text();
          if (text && text.includes("--spice-main")) return text;
        }
      } catch (_) {
        // Try next URL
      }
    }
    return null;
  }

  async function syncColors() {
    const css = await fetchFreshColors();
    if (!css || css === lastCss) return;
    lastCss = css;
    applyCss(css);
  }

  syncColors();
  setInterval(syncColors, 1500);
  window.addEventListener("focus", syncColors);
  document.addEventListener("visibilitychange", () => {
    if (!document.hidden) syncColors();
  });
})();
