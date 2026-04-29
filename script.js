const menuItems = [
  {
    id: "brasa-smash",
    name: "Brasa Smash",
    category: "burger",
    tag: "Mais vendido",
    price: 32,
    image: "assets/burger-smash.png",
    description: "Dois smash burgers, cheddar, cebola caramelizada, picles e molho brasa."
  },
  {
    id: "bacon-fire",
    name: "Bacon Fire",
    category: "burger",
    tag: "Defumado",
    price: 38,
    image: "assets/burger-bacon.png",
    description: "Blend 160g, bacon crocante, queijo prato, barbecue da casa e crispy onion."
  },
  {
    id: "green-burger",
    name: "Green Burger",
    category: "burger",
    tag: "Vegetariano",
    price: 34,
    image: "assets/burger-green.png",
    description: "Burger vegetal, queijo, rúcula, tomate tostado e maionese de ervas."
  },
  {
    id: "fritas-rusticas",
    name: "Fritas Rústicas",
    category: "side",
    tag: "Crocante",
    price: 18,
    image: "assets/fries.png",
    description: "Batatas rústicas com páprica, sal de ervas e aioli de alho assado."
  },
  {
    id: "onion-rings",
    name: "Onion Rings",
    category: "side",
    tag: "Porção",
    price: 21,
    image: "assets/onion-rings.png",
    description: "Anéis de cebola empanados, servidos com molho ranch levemente picante."
  },
  {
    id: "shake-baunilha",
    name: "Shake Baunilha",
    category: "drink",
    tag: "Gelado",
    price: 22,
    image: "assets/shake.png",
    description: "Milk-shake cremoso de baunilha com chantilly e calda de caramelo."
  }
];

const combos = [
  { id: "combo-classico", name: "Combo Clássico", price: 52 },
  { id: "combo-double", name: "Combo Double", price: 68 }
];

const cart = new Map();
const menuGrid = document.querySelector("#menuGrid");
const cartItems = document.querySelector("#cartItems");
const subtotalNode = document.querySelector("#subtotal");
const deliveryNode = document.querySelector("#delivery");
const totalNode = document.querySelector("#total");
const filters = document.querySelectorAll(".filter");
const form = document.querySelector("#checkoutForm");
const formStatus = document.querySelector("#formStatus");
const deliveryTypeSelect = document.querySelector('select[name="deliveryType"]');
const navToggle = document.querySelector(".nav-toggle");
const mainNav = document.querySelector(".main-nav");
const header = document.querySelector(".site-header");
const floatingCart = document.querySelector(".floating-cart");
const floatingCartCount = document.querySelector("#floatingCartCount");
const heroMedia = document.querySelector(".hero-media");
const whatsappNumber = "5511999999999";

function money(value) {
  return value.toLocaleString("pt-BR", { style: "currency", currency: "BRL" });
}

function renderMenu(category = "todos") {
  const visibleItems = category === "todos"
    ? menuItems
    : menuItems.filter((item) => item.category === category);

  menuGrid.innerHTML = visibleItems.map((item) => `
    <article class="menu-card" data-category="${item.category}" data-item="${item.id}">
      <img src="${item.image}" alt="${item.name}">
      <div class="menu-card-body">
        <div class="menu-card-top">
          <h3>${item.name}</h3>
          <strong class="price">${money(item.price)}</strong>
        </div>
        <p>${item.description}</p>
        <div class="menu-card-footer">
          <span class="tag">${item.tag}</span>
          <button class="button compact" type="button" data-add="${item.id}">Adicionar</button>
        </div>
      </div>
    </article>
  `).join("");
}

function addToCart(item) {
  const current = cart.get(item.id) || { ...item, quantity: 0 };
  current.quantity += 1;
  cart.set(item.id, current);
  renderCart();
  highlightAddedItem(item.id);
  bumpCart();
}

function changeQuantity(id, delta) {
  const item = cart.get(id);
  if (!item) return;
  item.quantity += delta;
  if (item.quantity <= 0) {
    cart.delete(id);
  } else {
    cart.set(id, item);
  }
  renderCart();
}

function renderCart() {
  const items = Array.from(cart.values());

  if (!items.length) {
    cartItems.innerHTML = '<p class="empty-cart">Seu carrinho está esperando o primeiro burger.</p>';
  } else {
    cartItems.innerHTML = items.map((item) => `
      <div class="cart-row">
        <div>
          <strong>${item.name}</strong>
          <span>${item.quantity} x ${money(item.price)}</span>
        </div>
        <div class="qty-control" aria-label="Quantidade de ${item.name}">
          <button type="button" data-qty="${item.id}" data-delta="-1" aria-label="Remover ${item.name}">-</button>
          <b>${item.quantity}</b>
          <button type="button" data-qty="${item.id}" data-delta="1" aria-label="Adicionar ${item.name}">+</button>
        </div>
      </div>
    `).join("");
  }

  const subtotal = items.reduce((sum, item) => sum + item.price * item.quantity, 0);
  const isPickup = deliveryTypeSelect.value === "Retirada";
  const delivery = subtotal > 0 && !isPickup ? 8 : 0;
  const itemCount = items.reduce((sum, item) => sum + item.quantity, 0);
  subtotalNode.textContent = money(subtotal);
  deliveryNode.textContent = money(delivery);
  totalNode.textContent = money(subtotal + delivery);
  floatingCartCount.textContent = itemCount;
  floatingCart.classList.toggle("visible", itemCount > 0);
}

function getOrderSummary() {
  const items = Array.from(cart.values());
  const subtotal = items.reduce((sum, item) => sum + item.price * item.quantity, 0);
  const isPickup = deliveryTypeSelect.value === "Retirada";
  const delivery = subtotal > 0 && !isPickup ? 8 : 0;
  const total = subtotal + delivery;

  return { items, subtotal, delivery, total };
}

function buildWhatsAppMessage(formData) {
  const { items, subtotal, delivery, total } = getOrderSummary();
  const deliveryType = formData.get("deliveryType");
  const deliveryLine = deliveryType === "Retirada" ? "Retirada no balcão" : "Entrega";
  const notes = formData.get("notes").trim() || "Sem observações";
  const itemLines = items
    .map((item) => `- ${item.quantity}x ${item.name} (${money(item.price * item.quantity)})`)
    .join("\n");

  return [
    "Olá! Quero fazer um pedido na Brasa Burger:",
    "",
    itemLines,
    "",
    `Subtotal: ${money(subtotal)}`,
    `Entrega: ${money(delivery)}`,
    `Total: ${money(total)}`,
    "",
    `Nome: ${formData.get("name").trim()}`,
    `Telefone: ${formData.get("phone").trim()}`,
    `Tipo: ${deliveryLine}`,
    `Endereço/observações: ${notes}`
  ].join("\n");
}

function highlightAddedItem(id) {
  const card = document.querySelector(`[data-item="${id}"]`);
  if (!card) return;
  card.classList.remove("added");
  window.requestAnimationFrame(() => card.classList.add("added"));
}

function bumpCart() {
  floatingCart.classList.remove("bump");
  window.requestAnimationFrame(() => floatingCart.classList.add("bump"));
}

filters.forEach((button) => {
  button.addEventListener("click", () => {
    filters.forEach((item) => item.classList.remove("active"));
    button.classList.add("active");
    renderMenu(button.dataset.filter);
  });
});

document.addEventListener("click", (event) => {
  const addButton = event.target.closest("[data-add]");
  const qtyButton = event.target.closest("[data-qty]");
  const comboButton = event.target.closest("[data-combo]");

  if (addButton) {
    const item = menuItems.find((entry) => entry.id === addButton.dataset.add);
    addToCart(item);
  }

  if (qtyButton) {
    changeQuantity(qtyButton.dataset.qty, Number(qtyButton.dataset.delta));
  }

  if (comboButton) {
    addToCart(combos[Number(comboButton.dataset.combo)]);
  }
});

form.addEventListener("submit", (event) => {
  event.preventDefault();

  if (!cart.size) {
    formStatus.textContent = "Adicione pelo menos um item ao carrinho.";
    return;
  }

  const data = new FormData(form);
  const customerName = data.get("name").trim();
  const message = buildWhatsAppMessage(data);
  const whatsappUrl = `https://wa.me/${whatsappNumber}?text=${encodeURIComponent(message)}`;
  formStatus.textContent = `Pedido pronto, ${customerName}. Abrindo WhatsApp para confirmar.`;
  window.open(whatsappUrl, "_blank", "noopener,noreferrer");
  form.reset();
  cart.clear();
  renderCart();
});

navToggle.addEventListener("click", () => {
  const isOpen = mainNav.classList.toggle("open");
  navToggle.setAttribute("aria-expanded", String(isOpen));
});

mainNav.addEventListener("click", () => {
  mainNav.classList.remove("open");
  navToggle.setAttribute("aria-expanded", "false");
});

deliveryTypeSelect.addEventListener("change", renderCart);

window.addEventListener("scroll", () => {
  header.classList.toggle("scrolled", window.scrollY > 20);
  if (heroMedia && window.innerWidth > 720) {
    heroMedia.style.setProperty("--scroll-shift", `${window.scrollY * 0.04}px`);
    heroMedia.style.translate = `0 ${window.scrollY * 0.04}px`;
  }
});

const revealObserver = new IntersectionObserver((entries) => {
  entries.forEach((entry) => {
    if (entry.isIntersecting) {
      entry.target.classList.add("visible");
      revealObserver.unobserve(entry.target);
    }
  });
}, { threshold: 0.16 });

document.querySelectorAll(".reveal").forEach((section) => {
  revealObserver.observe(section);
});

renderMenu();
renderCart();
