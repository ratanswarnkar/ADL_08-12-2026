document.addEventListener("DOMContentLoaded", () => {
  const html = document.documentElement;

  // DESKTOP TOGGLE
  document.querySelectorAll(".layout-menu-toggle").forEach(toggle => {
    toggle.addEventListener("click", e => {
      e.preventDefault();

      // Desktop only
      if (window.innerWidth >= 1200) {
        html.classList.toggle("layout-menu-collapsed");

        // OPTIONAL: persist state
        localStorage.setItem(
          "menuCollapsed",
          html.classList.contains("layout-menu-collapsed")
        );
      }
    });
  });

  // RESTORE STATE
  if (window.innerWidth >= 1200) {
    const collapsed = localStorage.getItem("menuCollapsed") === "true";
    html.classList.toggle("layout-menu-collapsed", collapsed);
  }
});
