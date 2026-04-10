// API Base URL
const API_BASE_URL = 'https://web-production-4c9c0.up.railway.app/api';

// Global Variables
let menuItems = [];
let cart = JSON.parse(localStorage.getItem('cart')) || [];
let currentFilter = 'all';

// DOM Elements
const menuGrid = document.getElementById('menu-items');
const cartBtn = document.getElementById('cart-btn');
const cartSidebar = document.getElementById('cart-sidebar');
const cartOverlay = document.getElementById('cart-overlay');
const closeCartBtn = document.getElementById('close-cart');
const cartItemsEl = document.getElementById('cart-items');
const cartTotalEl = document.getElementById('cart-total');
const cartCountEl = document.getElementById('cart-count');
const checkoutBtn = document.getElementById('checkout-btn');
const filterButtons = document.querySelectorAll('.filter-btn');
const orderModal = document.getElementById('order-modal');
const closeModalBtn = document.getElementById('close-modal');

// Initialize App
document.addEventListener('DOMContentLoaded', function() {
    console.log('🔍 DineQRve Frontend loaded');
    
    const orderType = localStorage.getItem('orderType');
    const tableNumber = localStorage.getItem('tableNumber');
    
    if (window.location.pathname.includes('menu.html') && (!orderType || orderType !== 'dine_in')) {
        console.log('No valid order type found, redirecting to landing');
        window.location.href = 'landing.html';
        return;
    }
    
    const tableBanner = document.getElementById('current-table');
    if (tableBanner && tableNumber) {
        tableBanner.textContent = tableNumber;
    }
    
    loadMenuItems();
    setupEventListeners();
    updateCart();
    loadPopularItems();
});

// Load menu items from API
async function loadMenuItems() {
    try {
        console.log('📡 Loading menu from API...');
        const response = await fetch(`${API_BASE_URL}/menu`);
        
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        menuItems = await response.json();
        console.log('✅ Menu items loaded:', menuItems);
        displayMenuItems(menuItems);
    } catch (error) {
        console.error('❌ Error loading menu:', error);
        showErrorMessage('Failed to load menu. Please refresh the page.');
    }
}

// Display menu items in grid
function displayMenuItems(items) {
    if (!items || items.length === 0) {
        menuGrid.innerHTML = `
            <div class="no-items" style="grid-column: 1 / -1; text-align: center; padding: 3rem;">
                <i class="fas fa-utensils" style="font-size: 3rem; color: #ccc; margin-bottom: 1rem;"></i>
                <p style="color: #666;">No menu items available at the moment.</p>
            </div>
        `;
        return;
    }

    const groupedItems = {};
    items.forEach(item => {
        const category = item.category || 'Uncategorized';
        if (!groupedItems[category]) groupedItems[category] = [];
        groupedItems[category].push(item);
    });

    let html = '';
    
    for (const [category, categoryItems] of Object.entries(groupedItems)) {
        html += `
            <div class="category-section" style="grid-column: 1 / -1; margin-top: 2rem;">
                <h2 class="category-title" style="color: #1a237e; border-bottom: 2px solid #1a237e; padding-bottom: 0.5rem;">
                    ${category}
                </h2>
            </div>
        `;
        
        categoryItems.forEach(item => {
            const isAvailable = item.is_available !== false && item.is_available !== 0;
            const price = parseFloat(item.price) || 0;
            const imageUrl = item.image_url ? item.image_url : '';
            
            html += `
                <div class="menu-item" data-category="${item.category || 'Uncategorized'}" data-id="${item.id}">
                    <div class="menu-item-image">
                        ${imageUrl ? 
                            `<img src="${imageUrl}" alt="${item.name}" onerror="this.onerror=null; this.parentElement.innerHTML='<i class=\'fas fa-utensils\'></i>';" style="width: 100%; height: 100%; object-fit: cover;">` : 
                            `<i class="fas fa-${getItemIcon(item.category)}"></i>`
                        }
                    </div>
                    <div class="menu-item-content">
                        <h3>${escapeHtml(item.name)}</h3>
                        <p class="item-description">${escapeHtml(item.description || 'Delicious menu item')}</p>
                        <div class="menu-item-price">
                            <span class="price">RM ${price.toFixed(2)}</span>
                            <button class="add-to-cart" 
                                    data-id="${item.id}"
                                    data-name="${escapeHtml(item.name)}"
                                    data-price="${price}"
                                    ${!isAvailable ? 'disabled' : ''}>
                                ${isAvailable ? 'Add to Cart' : 'Not Available'}
                            </button>
                        </div>
                    </div>
                </div>
            `;
        });
    }

    menuGrid.innerHTML = html;

    document.querySelectorAll('.add-to-cart').forEach(button => {
        button.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            addToCart(this);
        });
    });
}

// Get icon based on category
function getItemIcon(category) {
    if (!category) return 'hamburger';
    const icons = {
        'Main Course': 'utensils', 'Appetizer': 'apple-alt', 'Appetizers': 'apple-alt',
        'Beverage': 'coffee', 'Beverages': 'coffee', 'Dessert': 'ice-cream',
        'Desserts': 'ice-cream', 'Side': 'carrot', 'Sides': 'carrot',
        'Drink': 'glass-martini', 'Drinks': 'glass-martini'
    };
    return icons[category] || 'hamburger';
}

// ========== CART FUNCTIONS ==========

// Add to cart - shows instructions modal
function addToCart(button) {
    const id = parseInt(button.dataset.id);
    const name = button.dataset.name;
    const price = parseFloat(button.dataset.price);
    console.log('🛒 Adding to cart:', { id, name, price });
    showInstructionsModal(id, name, price);
}

// Show modal for special instructions
function showInstructionsModal(itemId, itemName, itemPrice) {
    const existingModal = document.querySelector('.instructions-modal');
    if (existingModal) existingModal.remove();
    
    const modal = document.createElement('div');
    modal.className = 'instructions-modal';
    modal.innerHTML = `
        <div class="instructions-modal-content">
            <div class="instructions-modal-header">
                <h3><i class="fas fa-pen"></i> ${escapeHtml(itemName)}</h3>
                <button class="modal-close" onclick="closeInstructionsModal()">&times;</button>
            </div>
            <div class="instructions-modal-body">
                <label>Special Instructions (optional):</label>
                <textarea id="instructions-${itemId}" rows="3" placeholder="e.g., Less ice, no spice, extra sauce, no onion, etc."></textarea>
                <small class="instruction-hint"><i class="fas fa-info-circle"></i> Leave empty for no special instructions</small>
            </div>
            <div class="instructions-modal-footer">
                <button class="btn-cancel" onclick="closeInstructionsModal()">Cancel</button>
                <button class="btn-add" onclick="addToCartWithInstructions(${itemId}, '${escapeHtml(itemName)}', ${itemPrice})">Add to Cart</button>
            </div>
        </div>
    `;
    document.body.appendChild(modal);
    
    setTimeout(() => {
        const textarea = document.getElementById(`instructions-${itemId}`);
        if (textarea) textarea.focus();
    }, 100);
}

function closeInstructionsModal() {
    const modal = document.querySelector('.instructions-modal');
    if (modal) modal.remove();
}

function addToCartWithInstructions(itemId, itemName, itemPrice) {
    console.log('🛒 addToCartWithInstructions:', { itemId, itemName, itemPrice });
    
    const instructionsInput = document.getElementById(`instructions-${itemId}`);
    const instructions = instructionsInput ? instructionsInput.value.trim() : '';
    
    let cart = JSON.parse(localStorage.getItem('cart')) || [];
    const existingItem = cart.find(item => item.id === itemId);
    
    if (existingItem) {
        existingItem.quantity += 1;
        if (instructions) {
            existingItem.instructions = existingItem.instructions 
                ? `${existingItem.instructions}, ${instructions}` 
                : instructions;
        }
    } else {
        cart.push({
            id: itemId,
            name: itemName,
            price: itemPrice,
            quantity: 1,
            instructions: instructions || ''
        });
    }
    
    localStorage.setItem('cart', JSON.stringify(cart));
    cart = JSON.parse(localStorage.getItem('cart')) || [];
    updateCart();
    showNotification(`${itemName} added to cart${instructions ? ' 📝' : ''}`, 'success');
    closeInstructionsModal();
}

// Quick add to cart (for popular items)
function quickAddToCart(itemId, itemName, itemPrice) {
    console.log('⚡ Quick add to cart:', { itemId, itemName, itemPrice });
    
    let cart = JSON.parse(localStorage.getItem('cart')) || [];
    const existingItem = cart.find(item => item.id === itemId);
    
    if (existingItem) {
        existingItem.quantity += 1;
    } else {
        cart.push({
            id: itemId,
            name: itemName,
            price: itemPrice,
            quantity: 1,
            instructions: ''
        });
    }
    
    localStorage.setItem('cart', JSON.stringify(cart));
    cart = JSON.parse(localStorage.getItem('cart')) || [];
    updateCart();
    showNotification(`${itemName} added to cart`, 'success');
}

// Update cart UI
function updateCart() {
    console.log('🔄 Updating cart UI');
    cart = JSON.parse(localStorage.getItem('cart')) || [];
    
    const totalItems = cart.reduce((sum, item) => sum + (item.quantity || 1), 0);
    if (cartCountEl) cartCountEl.textContent = totalItems;
    
    if (cartItemsEl) {
        if (cart.length === 0) {
            cartItemsEl.innerHTML = '<p class="empty-cart">Your cart is empty</p>';
        } else {
            let cartHtml = '';
            cart.forEach(item => {
                cartHtml += `
                    <div class="cart-item" data-id="${item.id}">
                        <div class="cart-item-info">
                            <h4>${escapeHtml(item.name)}</h4>
                            <p>RM ${item.price.toFixed(2)} each</p>
                            ${item.instructions ? `<small class="item-instructions"><i class="fas fa-note"></i> ${escapeHtml(item.instructions)}</small>` : ''}
                        </div>
                        <div class="cart-item-controls">
                            <button class="quantity-btn" onclick="updateQuantity(${item.id}, -1)">-</button>
                            <span class="quantity">${item.quantity}</span>
                            <button class="quantity-btn" onclick="updateQuantity(${item.id}, 1)">+</button>
                            <button class="remove-btn" onclick="removeFromCart(${item.id})">
                                <i class="fas fa-trash"></i>
                            </button>
                        </div>
                    </div>
                `;
            });
            cartItemsEl.innerHTML = cartHtml;
        }
    }
    
    const total = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);
    if (cartTotalEl) cartTotalEl.textContent = `RM ${total.toFixed(2)}`;
    console.log('✅ Cart updated, items:', cart.length);
}

// Update item quantity
function updateQuantity(id, change) {
    const itemIndex = cart.findIndex(item => item.id === id);
    if (itemIndex !== -1) {
        cart[itemIndex].quantity += change;
        if (cart[itemIndex].quantity <= 0) {
            cart.splice(itemIndex, 1);
            showNotification('Item removed from cart', 'info');
        } else {
            showNotification('Cart updated', 'info');
        }
        localStorage.setItem('cart', JSON.stringify(cart));
        updateCart();
    }
}

// Remove item from cart
function removeFromCart(id) {
    cart = cart.filter(item => item.id !== id);
    localStorage.setItem('cart', JSON.stringify(cart));
    updateCart();
    showNotification('Item removed from cart', 'info');
}

// Helper function to escape HTML
function escapeHtml(text) {
    if (!text) return '';
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

// Show notification
function showNotification(message, type = 'success') {
    const colors = { success: '#2e7d32', error: '#d32f2f', info: '#1a237e', warning: '#f57c00' };
    const icons = { success: 'check-circle', error: 'exclamation-circle', info: 'info-circle', warning: 'exclamation-triangle' };
    
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    notification.innerHTML = `<i class="fas fa-${icons[type]}"></i><span>${message}</span>`;
    notification.style.cssText = `
        position: fixed; top: 20px; right: 20px; background: ${colors[type]}; color: white;
        padding: 12px 24px; border-radius: 6px; display: flex; align-items: center; gap: 10px;
        z-index: 1001; animation: slideIn 0.3s ease; box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    `;
    
    if (!document.getElementById('notification-styles')) {
        const style = document.createElement('style');
        style.id = 'notification-styles';
        style.textContent = `
            @keyframes slideIn { from { transform: translateX(100%); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
            @keyframes slideOut { from { transform: translateX(0); opacity: 1; } to { transform: translateX(100%); opacity: 0; } }
        `;
        document.head.appendChild(style);
    }
    
    document.body.appendChild(notification);
    setTimeout(() => {
        notification.style.animation = 'slideOut 0.3s ease';
        setTimeout(() => notification.remove(), 300);
    }, 3000);
}

// Show error message in menu
function showErrorMessage(message) {
    if (menuGrid) {
        menuGrid.innerHTML = `
            <div class="error-message" style="grid-column: 1 / -1; text-align: center; padding: 3rem;">
                <i class="fas fa-exclamation-triangle" style="font-size: 3rem; color: #d32f2f; margin-bottom: 1rem;"></i>
                <p style="color: #d32f2f; margin-bottom: 1rem;">${message}</p>
                <button onclick="location.reload()" style="padding: 0.5rem 2rem; background: #1a237e; color: white; border: none; border-radius: 4px; cursor: pointer;">Retry</button>
            </div>
        `;
    }
}

// Setup event listeners
function setupEventListeners() {
    if (cartBtn) cartBtn.addEventListener('click', function(e) { e.preventDefault(); cartSidebar.classList.add('open'); cartOverlay.style.display = 'block'; });
    if (closeCartBtn) closeCartBtn.addEventListener('click', closeCart);
    if (cartOverlay) cartOverlay.addEventListener('click', closeCart);
    
    if (filterButtons) {
        filterButtons.forEach(button => {
            button.addEventListener('click', function() {
                filterButtons.forEach(btn => btn.classList.remove('active'));
                this.classList.add('active');
                currentFilter = this.dataset.category;
                filterMenuItems();
            });
        });
    }
    
    if (checkoutBtn) checkoutBtn.addEventListener('click', placeOrder);
    if (closeModalBtn) closeModalBtn.addEventListener('click', () => { orderModal.style.display = 'none'; });
    document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeCart(); });
}

function closeCart() {
    if (cartSidebar) cartSidebar.classList.remove('open');
    if (cartOverlay) cartOverlay.style.display = 'none';
}

function filterMenuItems() {
    let filteredItems = menuItems;
    if (currentFilter !== 'all') {
        filteredItems = menuItems.filter(item => (item.category || 'Uncategorized') === currentFilter);
    }
    displayMenuItems(filteredItems);
}

// Place order and redirect to checkout
async function placeOrder() {
    console.log('🔍 placeOrder() called');
    if (cart.length === 0) { showNotification('Your cart is empty!', 'error'); return; }
    
    const customerName = prompt('Enter your name for this order:', localStorage.getItem('customerName') || 'Customer');
    if (!customerName) { showNotification('Name is required!', 'error'); return; }
    
    localStorage.setItem('customerName', customerName);
    const subtotal = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);
    const total = subtotal + (subtotal * 0.06);
    localStorage.setItem('orderTotal', total.toString());
    
    showNotification('Redirecting to checkout...', 'info');
    closeCart();
    window.location.href = 'checkout.html';
}

function goToCheckout() {
    if (cart.length === 0) { showNotification('Your cart is empty!', 'error'); return; }
    if (!localStorage.getItem('customerName')) {
        const name = prompt('Enter your name:', 'Customer');
        if (!name) { showNotification('Name is required', 'error'); return; }
        localStorage.setItem('customerName', name);
    }
    const subtotal = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);
    localStorage.setItem('orderTotal', (subtotal + (subtotal * 0.06)).toString());
    window.location.href = 'checkout.html';
}

// Load AI popular items
async function loadPopularItems() {
    try {
        const response = await fetch(`${API_BASE_URL}/ai-analytics/popular?limit=4`);
        const data = await response.json();
        if (data.success && data.data.length > 0) displayPopularItems(data.data);
    } catch (error) { console.log('Popular items not available:', error); }
}

function displayPopularItems(items) {
    const menuContainer = document.getElementById('menu-items');
    if (!menuContainer) return;
    
    const popularSection = document.createElement('div');
    popularSection.className = 'popular-section';
    popularSection.innerHTML = `
        <div class="popular-header">
            <i class="fas fa-fire"></i>
            <h3>🔥 AI Picks - Popular Today</h3>
            <span class="ai-badge">Powered by AI</span>
        </div>
        <div class="popular-grid">
            ${items.map(item => `
                <div class="popular-item" onclick="quickAddToCart(${item.id}, '${escapeHtml(item.name)}', ${item.price})">
                    <div class="popular-rank">#${item.popularity_score}%</div>
                    <div class="popular-image">${item.image_url ? `<img src="${item.image_url}" alt="${item.name}">` : `<i class="fas fa-utensils"></i>`}</div>
                    <div class="popular-info">
                        <h4>${escapeHtml(item.name)}</h4>
                        <p>RM ${parseFloat(item.price).toFixed(2)}</p>
                        <span class="popular-badge">${item.badge}</span>
                    </div>
                </div>
            `).join('')}
        </div>
    `;
    menuContainer.insertBefore(popularSection, menuContainer.firstChild);
}