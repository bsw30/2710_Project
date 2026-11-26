const navigation = [
  { href: "index.html", label: "Shop dinos" },
  { href: "customers.html", label: "Customers" },
  { href: "cart.html", label: "Cart" },
  { href: "admin.html", label: "Inventory" },
  { href: "reports.html", label: "Reports" },
];

const currentPage = window.location.pathname.split("/").pop() || "index.html";
const navRoot = document.querySelector("#nav");

if (navRoot) {
  navRoot.innerHTML = `
    <nav class="navbar navbar-expand bg-light border-bottom" aria-label="Main navigation">
      <div class="container">
        <a class="navbar-brand fw-bold" href="index.html">Tiny Time</a>
        <div class="navbar-nav ms-auto flex-wrap">
          ${navigation
            .map(({ href, label }) => `<a class="nav-link${currentPage === href ? " active fw-semibold" : ""}" href="${href}"${currentPage === href ? ' aria-current="page"' : ""}>${label}</a>`)
            .join("")}
        </div>
      </div>
    </nav>`;
}

const footerRoot = document.querySelector("#footer");
if (footerRoot) {
  footerRoot.innerHTML = `
    <footer class="border-top py-4 mt-5 text-muted small">
      <div class="container d-flex flex-wrap justify-content-between align-items-center gap-2">
        <a class="fw-bold text-dark text-decoration-none" href="index.html">Tiny Time</a>
        <span>Little dinos. Big adventures.</span>
        <span>© ${new Date().getFullYear()} Tiny Time</span>
      </div>
    </footer>`;
}

const products = [
  { productId: 1, name: "Tyrannosaurus rex", category: "Predator", price: 6},
  { productId: 2, name: "Triceratops", category: "Herbivore", price: 7, image: "images/tric_01.jpg"},
  { productId: 3, name: "Stegosaurus", category: "Herbivore", price: 6, image: "images/steg_01.jpg"},
  { productId: 4, name: "Velociraptor", category: "Predator", price: 5},
];

const results = document.querySelector("#results");
const filterForm = document.querySelector("#filters");

if (results && filterForm) {
  const searchInput = document.querySelector("#q");
  const categorySelect = document.querySelector("#category");
  const maxPriceInput = document.querySelector("#maxPrice");
  const sortSelect = document.querySelector("#sort");
  const countLabel = document.querySelector("#results-count");

  const renderProducts = () => {
    const query = searchInput.value.trim().toLocaleLowerCase();
    const category = categorySelect.value;
    const maxPrice = Number(maxPriceInput.value);
    const hasMaxPrice = maxPriceInput.value !== "";
    const sort = sortSelect.value;

    const visibleProducts = products
      .filter((product) => product.name.toLocaleLowerCase().includes(query))
      .filter((product) => !category || product.category === category)
      .filter((product) => !hasMaxPrice || product.price <= maxPrice)
      .sort((a, b) => {
        if (sort === "price_asc") return a.price - b.price;
        if (sort === "price_desc") return b.price - a.price;
        return a.name.localeCompare(b.name);
      });

    countLabel.textContent = visibleProducts.length
      ? `${visibleProducts.length} little ${visibleProducts.length === 1 ? "legend" : "legends"}`
      : "No dinos found — try a different search.";

    results.innerHTML = visibleProducts.map((product) => {
      const media = product.image
        ? `<img src="${product.image}" alt="${product.name}" class="card-img-top border-bottom" style="height: 160px; object-fit: cover;">`
        : `<div class="bg-light border-bottom d-flex align-items-center justify-content-center text-muted" style="height: 160px;">${product.name}</div>`;
      const meta = product.tag ? `${product.category} · ${product.tag}` : product.category;

      return `
      <div class="col">
        <article class="card h-100 overflow-hidden">
          ${media}
          <div class="card-body d-flex justify-content-between align-items-start">
            <div>
              <p class="small text-muted mb-1">${meta}</p>
              <h3 class="h5 mb-0">${product.name}</h3>
            </div>
            <span class="fw-semibold">$${product.price.toFixed(2)}</span>
          </div>
        </article>
      </div>`;
    }).join("");
  };

  filterForm.addEventListener("submit", (event) => event.preventDefault());
  filterForm.addEventListener("input", renderProducts);
  filterForm.addEventListener("change", renderProducts);
  renderProducts();
}
