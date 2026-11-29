// js/tinytimedata.js — bare-minimum dummy data from Tiny Time SQL

const TinyTimeData = {
  regions: [
    { regionId: 1, regionName: "Northeast", managerId: 1 },
    { regionId: 2, regionName: "Midwest", managerId: 6 },
    { regionId: 3, regionName: "South", managerId: 9 }
  ],

  stores: [
    { storeId: 1, street: "600 Grant St", city: "Pittsburgh", state: "PA", zip: "15219", managerId: 2, regionId: 1 },
    { storeId: 2, street: "1500 Market St", city: "Philadelphia", state: "PA", zip: "19102", managerId: 4, regionId: 1 },
    { storeId: 3, street: "200 Public Sq", city: "Cleveland", state: "OH", zip: "44114", managerId: 7, regionId: 2 },
    { storeId: 4, street: "50 N High St", city: "Columbus", state: "OH", zip: "43215", managerId: 8, regionId: 2 },
    { storeId: 5, street: "100 Peachtree St NW", city: "Atlanta", state: "GA", zip: "30303", managerId: 10, regionId: 3 }
  ],

  salespersons: [
    { salespersonId: 1, name: "Brianna Williams", street: "22 Murray Ave", city: "Pittsburgh", state: "PA", zip: "15217", email: "bwilliams@tinytime.co", jobTitle: "Regional Manager", salary: 86000, storeId: 1 },
    { salespersonId: 2, name: "Sarah Martino", street: "1810 Penn Ave", city: "Pittsburgh", state: "PA", zip: "15222", email: "smartino@tinytime.co", jobTitle: "Store Manager", salary: 64000, storeId: 1 },
    { salespersonId: 3, name: "Kelly Bench", street: "415 S Craig St", city: "Pittsburgh", state: "PA", zip: "15213", email: "kbench@tinytime.co", jobTitle: "Sales Associate", salary: 39500, storeId: 1 },
    { salespersonId: 4, name: "Anna Fitzgibbon", street: "2100 Spruce St", city: "Philadelphia", state: "PA", zip: "19103", email: "afitzgibbon@tinytime.co", jobTitle: "Store Manager", salary: 65500, storeId: 2 },
    { salespersonId: 5, name: "Tyler Regrut", street: "930 N 2nd St", city: "Philadelphia", state: "PA", zip: "19123", email: "tregrut@tinytime.co", jobTitle: "Sales Associate", salary: 38000, storeId: 2 },
    { salespersonId: 6, name: "Courtney Sheridan", street: "3200 Lorain Ave", city: "Cleveland", state: "OH", zip: "44113", email: "csheridan@tinytime.co", jobTitle: "Regional Manager", salary: 84000, storeId: 3 },
    { salespersonId: 7, name: "Joy Gimei", street: "1400 W 25th St", city: "Cleveland", state: "OH", zip: "44113", email: "jgimei@tinytime.co", jobTitle: "Store Manager", salary: 61000, storeId: 3 },
    { salespersonId: 8, name: "Lionel Deans", street: "75 E Gay St", city: "Columbus", state: "OH", zip: "43215", email: "ldeans@tinytime.co", jobTitle: "Store Manager", salary: 62000, storeId: 4 },
    { salespersonId: 9, name: "Yenok Admassu", street: "880 Glenwood Ave SE", city: "Atlanta", state: "GA", zip: "30316", email: "yadmassu@tinytime.co", jobTitle: "Regional Manager", salary: 88000, storeId: 5 },
    { salespersonId: 10, name: "Ty Allen", street: "455 Edgewood Ave SE", city: "Atlanta", state: "GA", zip: "30312", email: "tallen@tinytime.co", jobTitle: "Store Manager", salary: 63000, storeId: 5 },
    { salespersonId: 11, name: "Laiba Awan", street: "1020 Piedmont Ave NE", city: "Atlanta", state: "GA", zip: "30309", email: "lawan@tinytime.co", jobTitle: "Sales Associate", salary: 41000, storeId: 5 }
  ],

  products: [
    { productId: 1, name: "Tyrannosaurus rex", category: "Carnivore", description: "The tiny tyrant with a big roar. Hand-painted 2-inch figure.", price: 6.00, cost: 2.40, stock: 40, imageUrl: "images/tyran_01.jpg", active: true },
    { productId: 2, name: "Triceratops", category: "Herbivore", description: "Three horns, one big heart. A sturdy shelf guardian.", price: 7.00, cost: 2.80, stock: 35, imageUrl: "images/tric_01.jpg", active: true },
    { productId: 3, name: "Stegosaurus", category: "Herbivore", description: "Plates up, tail spikes ready. Gentle, but not a pushover.", price: 6.00, cost: 2.30, stock: 30, imageUrl: "images/steg_01.jpg", active: true },
    { productId: 4, name: "Velociraptor", category: "Carnivore", description: "Small, speedy, and always plotting something.", price: 5.00, cost: 1.90, stock: 28, imageUrl: "images/veloc_01.jpg", active: true },
    { productId: 5, name: "Spinosaurus", category: "Carnivore", description: "Sail-backed river hunter with a flair for drama.", price: 7.00, cost: 2.90, stock: 22, imageUrl: "images/spino_01.jpg", active: true },
    { productId: 6, name: "Brachiosaurus", category: "Herbivore", description: "The tallest little legend. Reaches the top shelf with ease.", price: 8.00, cost: 3.40, stock: 18, imageUrl: "images/brachio_01.jpg", active: true },
    { productId: 7, name: "Ankylosaurus", category: "Herbivore", description: "Armored from nose to club tail. Excellent desk bodyguard.", price: 6.00, cost: 2.50, stock: 25, imageUrl: "images/ankylo_01.jpg", active: true },
    { productId: 8, name: "Allosaurus", category: "Carnivore", description: "The Jurassic original apex Carnivore, now pocket-sized.", price: 6.00, cost: 2.60, stock: 20, imageUrl: "images/allo_01.jpg", active: true },
    { productId: 9, name: "Pteranodon", category: "Flyer", description: "Wings wide, crest high. Hangs out above the herd.", price: 5.00, cost: 1.80, stock: 30, imageUrl: "images/pteran_01.jpg", active: true },
    { productId: 10, name: "Quetzalcoatlus", category: "Flyer", description: "As tall as a giraffe in real life. Delightfully tiny here.", price: 7.00, cost: 3.10, stock: 4, imageUrl: "images/quetz_01.jpg", active: true },
    { productId: 11, name: "Mosasaurus", category: "Swimmer", description: "Ruler of the ancient seas, now ruler of the bathtub.", price: 8.00, cost: 3.50, stock: 9, imageUrl: "images/mosas_01.jpg", active: true },
    { productId: 12, name: "Plesiosaurus", category: "Swimmer", description: "Long neck, four flippers, endless curiosity.", price: 6.00, cost: 2.40, stock: 16, imageUrl: "images/plesi_01.jpg", active: true },
    { productId: 13, name: "Dilophosaurus", category: "Carnivore", description: "Frilled and fabulous. Retired from the catalog in November.", price: 5.00, cost: 2.00, stock: 6, imageUrl: "images/diloph_01.jpg", active: false }
  ],

  customers: [
    { customerId: 1, name: "Melinda Wedde", street: "412 Forbes Ave", city: "Pittsburgh", state: "PA", zip: "15213", kind: "home", maritalStatus: "single", gender: "female", age: 24, income: 38000 },
    { customerId: 2, name: "Matt Bissert", street: "88 Walnut St", city: "Philadelphia", state: "PA", zip: "19106", kind: "home", maritalStatus: "married", gender: "male", age: 41, income: 92000 },
    { customerId: 3, name: "Lauren Carrier", street: "1520 Euclid Ave", city: "Cleveland", state: "OH", zip: "44115", kind: "home", maritalStatus: "married", gender: "female", age: 35, income: 76000 },
    { customerId: 4, name: "Shivangi Tiwari", street: "300 Peachtree St NE", city: "Atlanta", state: "GA", zip: "30308", kind: "home", maritalStatus: "single", gender: "non-binary", age: 29, income: 54000 },
    { customerId: 5, name: "Jordan Rivera", street: "17 Liberty Ave", city: "Pittsburgh", state: "PA", zip: "15222", kind: "home", maritalStatus: "divorced", gender: "male", age: 52, income: 68000 },
    { customerId: 6, name: "Katie Kim", street: "640 Market St", city: "Philadelphia", state: "PA", zip: "19106", kind: "home", maritalStatus: "married", gender: "female", age: 19, income: 15000 },
    { customerId: 7, name: "Samuel Onofrey", street: "220 E 9th St", city: "Cleveland", state: "OH", zip: "44114", kind: "home", maritalStatus: "widowed", gender: "male", age: 67, income: 45000 },
    { customerId: 8, name: "PNC Financial Services", street: "300 Fifth St", city: "Pittsburgh", state: "PA", zip: "15222", kind: "business", businessCategory: "Bank", grossIncome: 850000 },
    { customerId: 9, name: "University of Pittsburgh", street: "4200 Fifth Ave", city: "Pittsburgh", state: "PA", zip: "15260", kind: "business", businessCategory: "University", grossIncome: 2400000 },
    { customerId: 10, name: "Goldman Sachs", street: "3550 Peachtree Rd. NE, Suite 1000", city: "Atlanta", state: "GA", zip: "30326", kind: "business", businessCategory: "Bank", grossIncome: 1200000 },
    { customerId: 11, name: "Cleveland Municipal Court", street: "1200 Ontario Street", city: "Cleveland", state: "OH", zip: "44113", kind: "business", businessCategory: "Judicial", grossIncome: 430000 },
    { customerId: 12, name: "Motion House Fitness", street: "1622 W Passyunk Ave", city: "Philadelphia", state: "PA", zip: "19145", kind: "business", businessCategory: "Fitness", grossIncome: 610000 }
  ],

  cartItems: [
    { customerId: 1, productId: 2, quantity: 2 },
    { customerId: 1, productId: 9, quantity: 1 },
    { customerId: 8, productId: 1, quantity: 10 }
  ],

  orders: [
    { orderId: 1, orderDate: "2026-09-02", customerId: 1, salespersonId: 2 },
    { orderId: 2, orderDate: "2026-09-05", customerId: 8, salespersonId: 3 },
    { orderId: 3, orderDate: "2026-09-08", customerId: 2, salespersonId: 4 },
    { orderId: 4, orderDate: "2026-09-12", customerId: 10, salespersonId: 10 },
    { orderId: 5, orderDate: "2026-09-15", customerId: 3, salespersonId: 7 },
    { orderId: 6, orderDate: "2026-09-19", customerId: 9, salespersonId: 1 },
    { orderId: 7, orderDate: "2026-09-23", customerId: 4, salespersonId: 11 },
    { orderId: 8, orderDate: "2026-09-27", customerId: 11, salespersonId: 6 },
    { orderId: 9, orderDate: "2026-09-30", customerId: 12, salespersonId: 5 },
    { orderId: 10, orderDate: "2026-10-03", customerId: 5, salespersonId: 2 },
    { orderId: 11, orderDate: "2026-10-06", customerId: 8, salespersonId: 2 },
    { orderId: 12, orderDate: "2026-10-09", customerId: 6, salespersonId: 5 },
    { orderId: 13, orderDate: "2026-10-12", customerId: 7, salespersonId: 7 },
    { orderId: 14, orderDate: "2026-10-15", customerId: 10, salespersonId: 9 },
    { orderId: 15, orderDate: "2026-10-18", customerId: 1, salespersonId: 3 },
    { orderId: 16, orderDate: "2026-10-21", customerId: 9, salespersonId: 1 },
    { orderId: 17, orderDate: "2026-10-24", customerId: 3, salespersonId: 8 },
    { orderId: 18, orderDate: "2026-10-27", customerId: 11, salespersonId: 8 },
    { orderId: 19, orderDate: "2026-10-30", customerId: 2, salespersonId: 4 },
    { orderId: 20, orderDate: "2026-11-02", customerId: 12, salespersonId: 4 },
    { orderId: 21, orderDate: "2026-11-05", customerId: 4, salespersonId: 10 },
    { orderId: 22, orderDate: "2026-11-08", customerId: 8, salespersonId: 3 },
    { orderId: 23, orderDate: "2026-11-11", customerId: 5, salespersonId: 1 },
    { orderId: 24, orderDate: "2026-11-14", customerId: 10, salespersonId: 11 },
    { orderId: 25, orderDate: "2026-11-17", customerId: 7, salespersonId: 6 },
    { orderId: 26, orderDate: "2026-11-19", customerId: 9, salespersonId: 2 },
    { orderId: 27, orderDate: "2026-11-21", customerId: 6, salespersonId: 4 },
    { orderId: 28, orderDate: "2026-11-23", customerId: 11, salespersonId: 7 },
    { orderId: 29, orderDate: "2026-11-24", customerId: 1, salespersonId: 2 },
    { orderId: 30, orderDate: "2026-11-25", customerId: 3, salespersonId: 6 }
  ],

  orderItems: [
    { orderItemId: 1, orderId: 1, productId: 1, quantity: 2, unitPrice: 5.50, unitCost: 2.20 },
    { orderItemId: 2, orderId: 1, productId: 2, quantity: 1, unitPrice: 7.00, unitCost: 2.80 },
    { orderItemId: 3, orderId: 2, productId: 1, quantity: 20, unitPrice: 5.50, unitCost: 2.20 },
    { orderItemId: 4, orderId: 2, productId: 2, quantity: 15, unitPrice: 7.00, unitCost: 2.80 },
    { orderItemId: 5, orderId: 2, productId: 4, quantity: 12, unitPrice: 5.00, unitCost: 1.90 },
    { orderItemId: 6, orderId: 3, productId: 3, quantity: 1, unitPrice: 6.00, unitCost: 2.30 },
    { orderItemId: 7, orderId: 3, productId: 9, quantity: 2, unitPrice: 5.00, unitCost: 1.80 },
    { orderItemId: 8, orderId: 4, productId: 9, quantity: 25, unitPrice: 5.00, unitCost: 1.80 },
    { orderItemId: 9, orderId: 4, productId: 10, quantity: 10, unitPrice: 7.00, unitCost: 3.10 },
    { orderItemId: 10, orderId: 4, productId: 4, quantity: 18, unitPrice: 5.00, unitCost: 1.90 },
    { orderItemId: 11, orderId: 5, productId: 6, quantity: 1, unitPrice: 8.00, unitCost: 3.40 },
    { orderItemId: 12, orderId: 5, productId: 7, quantity: 1, unitPrice: 6.00, unitCost: 2.50 },
    { orderItemId: 13, orderId: 6, productId: 2, quantity: 12, unitPrice: 7.00, unitCost: 2.80 },
    { orderItemId: 14, orderId: 6, productId: 3, quantity: 12, unitPrice: 6.00, unitCost: 2.30 },
    { orderItemId: 15, orderId: 6, productId: 6, quantity: 10, unitPrice: 8.00, unitCost: 3.40 },
    { orderItemId: 16, orderId: 6, productId: 11, quantity: 8, unitPrice: 8.00, unitCost: 3.50 },
    { orderItemId: 17, orderId: 7, productId: 5, quantity: 2, unitPrice: 7.00, unitCost: 2.90 },
    { orderItemId: 18, orderId: 7, productId: 1, quantity: 1, unitPrice: 5.50, unitCost: 2.20 },
    { orderItemId: 19, orderId: 8, productId: 7, quantity: 15, unitPrice: 6.00, unitCost: 2.50 },
    { orderItemId: 20, orderId: 8, productId: 3, quantity: 10, unitPrice: 6.00, unitCost: 2.30 },
    { orderItemId: 21, orderId: 9, productId: 1, quantity: 15, unitPrice: 5.50, unitCost: 2.20 },
    { orderItemId: 22, orderId: 9, productId: 8, quantity: 10, unitPrice: 6.00, unitCost: 2.60 },
    { orderItemId: 23, orderId: 9, productId: 13, quantity: 10, unitPrice: 5.00, unitCost: 2.00 },
    { orderItemId: 24, orderId: 10, productId: 8, quantity: 1, unitPrice: 6.00, unitCost: 2.60 },
    { orderItemId: 25, orderId: 10, productId: 13, quantity: 1, unitPrice: 5.00, unitCost: 2.00 },
    { orderItemId: 26, orderId: 11, productId: 5, quantity: 10, unitPrice: 7.00, unitCost: 2.90 },
    { orderItemId: 27, orderId: 11, productId: 9, quantity: 10, unitPrice: 5.00, unitCost: 1.80 },
    { orderItemId: 28, orderId: 11, productId: 12, quantity: 8, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 29, orderId: 12, productId: 2, quantity: 1, unitPrice: 7.00, unitCost: 2.80 },
    { orderItemId: 30, orderId: 13, productId: 11, quantity: 1, unitPrice: 8.00, unitCost: 3.50 },
    { orderItemId: 31, orderId: 13, productId: 12, quantity: 1, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 32, orderId: 14, productId: 1, quantity: 24, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 33, orderId: 14, productId: 5, quantity: 12, unitPrice: 7.00, unitCost: 2.90 },
    { orderItemId: 34, orderId: 14, productId: 13, quantity: 8, unitPrice: 5.00, unitCost: 2.00 },
    { orderItemId: 35, orderId: 15, productId: 10, quantity: 1, unitPrice: 7.00, unitCost: 3.10 },
    { orderItemId: 36, orderId: 15, productId: 9, quantity: 1, unitPrice: 5.00, unitCost: 1.80 },
    { orderItemId: 37, orderId: 16, productId: 10, quantity: 6, unitPrice: 7.00, unitCost: 3.10 },
    { orderItemId: 38, orderId: 16, productId: 11, quantity: 10, unitPrice: 8.00, unitCost: 3.50 },
    { orderItemId: 39, orderId: 16, productId: 12, quantity: 10, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 40, orderId: 17, productId: 1, quantity: 2, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 41, orderId: 17, productId: 4, quantity: 2, unitPrice: 5.00, unitCost: 1.90 },
    { orderItemId: 42, orderId: 18, productId: 2, quantity: 10, unitPrice: 7.00, unitCost: 2.80 },
    { orderItemId: 43, orderId: 18, productId: 6, quantity: 6, unitPrice: 8.00, unitCost: 3.40 },
    { orderItemId: 44, orderId: 19, productId: 1, quantity: 3, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 45, orderId: 19, productId: 5, quantity: 1, unitPrice: 7.00, unitCost: 2.90 },
    { orderItemId: 46, orderId: 19, productId: 11, quantity: 1, unitPrice: 8.00, unitCost: 3.50 },
    { orderItemId: 47, orderId: 20, productId: 4, quantity: 12, unitPrice: 5.00, unitCost: 1.90 },
    { orderItemId: 48, orderId: 20, productId: 9, quantity: 12, unitPrice: 5.00, unitCost: 1.80 },
    { orderItemId: 49, orderId: 20, productId: 8, quantity: 6, unitPrice: 6.00, unitCost: 2.60 },
    { orderItemId: 50, orderId: 21, productId: 6, quantity: 1, unitPrice: 8.00, unitCost: 3.40 },
    { orderItemId: 51, orderId: 21, productId: 3, quantity: 2, unitPrice: 6.00, unitCost: 2.30 },
    { orderItemId: 52, orderId: 22, productId: 1, quantity: 18, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 53, orderId: 22, productId: 2, quantity: 12, unitPrice: 7.00, unitCost: 2.80 },
    { orderItemId: 54, orderId: 22, productId: 7, quantity: 10, unitPrice: 6.00, unitCost: 2.50 },
    { orderItemId: 55, orderId: 23, productId: 11, quantity: 2, unitPrice: 8.00, unitCost: 3.50 },
    { orderItemId: 56, orderId: 24, productId: 2, quantity: 15, unitPrice: 7.00, unitCost: 2.80 },
    { orderItemId: 57, orderId: 24, productId: 12, quantity: 10, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 58, orderId: 24, productId: 10, quantity: 5, unitPrice: 7.00, unitCost: 3.10 },
    { orderItemId: 59, orderId: 25, productId: 3, quantity: 1, unitPrice: 6.00, unitCost: 2.30 },
    { orderItemId: 60, orderId: 25, productId: 7, quantity: 1, unitPrice: 6.00, unitCost: 2.50 },
    { orderItemId: 61, orderId: 25, productId: 1, quantity: 1, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 62, orderId: 26, productId: 1, quantity: 12, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 63, orderId: 26, productId: 4, quantity: 10, unitPrice: 5.00, unitCost: 1.90 },
    { orderItemId: 64, orderId: 26, productId: 10, quantity: 8, unitPrice: 7.00, unitCost: 3.10 },
    { orderItemId: 65, orderId: 27, productId: 9, quantity: 2, unitPrice: 5.00, unitCost: 1.80 },
    { orderItemId: 66, orderId: 27, productId: 12, quantity: 1, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 67, orderId: 28, productId: 1, quantity: 10, unitPrice: 6.00, unitCost: 2.40 },
    { orderItemId: 68, orderId: 28, productId: 9, quantity: 8, unitPrice: 5.00, unitCost: 1.80 },
    { orderItemId: 69, orderId: 29, productId: 5, quantity: 1, unitPrice: 7.00, unitCost: 2.90 },
    { orderItemId: 70, orderId: 29, productId: 6, quantity: 1, unitPrice: 8.00, unitCost: 3.40 },
    { orderItemId: 71, orderId: 30, productId: 10, quantity: 1, unitPrice: 7.00, unitCost: 3.10 },
    { orderItemId: 72, orderId: 30, productId: 2, quantity: 2, unitPrice: 7.00, unitCost: 2.80 }
  ],

  shopperId: 1,

  activeProducts() {
    return this.products.filter((p) => p.active);
  }
};

// Keep changes between pages. To reset the demo, clear this site's data in the browser.
const savedData = localStorage.getItem("tinytime-data-v1");
if (savedData) Object.assign(TinyTimeData, JSON.parse(savedData));
TinyTimeData.save = () => localStorage.setItem("tinytime-data-v1", JSON.stringify(TinyTimeData));