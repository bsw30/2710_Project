const navigation = [
  { href: "index.html", label: "Shop dinos" },
  { href: "customers.html", label: "Customers" },
  { href: "cart.html", label: "Cart" },
  { href: "admin.html", label: "Inventory" },
  { href: "reports.html", label: "Reports" },
];

const currentPage = window.location.pathname.split("/").pop() || "index.html";

document.querySelector("#nav").innerHTML = `
    <nav class="navbar navbar-expand bg-light border-bottom" aria-label="Main navigation">
      <div class="container">
        <a class="navbar-brand fw-bold" href="index.html">Tiny Time</a>
        <div class="navbar-nav ms-auto flex-wrap">
          ${navigation
            .map(({ href, label }) => {
              const active = currentPage === href;
              return `<a class="nav-link${active ? " active fw-semibold" : ""}" href="${href}"${active ? ' aria-current="page"' : ""}>${label}</a>`;
            })
            .join("")}
        </div>
      </div>
    </nav>`;

document.querySelector("#footer").innerHTML = `
    <footer class="border-top py-4 mt-5 text-muted small">
      <div class="container d-flex flex-wrap justify-content-between align-items-center gap-2">
        <a class="fw-bold text-dark text-decoration-none" href="index.html">Tiny Time</a>
        <span>Little dinos. Big adventures.</span>
        <span>© ${new Date().getFullYear()} Tiny Time</span>
      </div>
    </footer>`;