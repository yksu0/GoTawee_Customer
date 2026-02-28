// Go Tawi HomeScreen functionality
class GoTawiApp {
    constructor() {
        this.cart = [];
        this.favorites = new Set();
        this.activeCategory = null;
        
        this.init();
    }

    init() {
        this.setupEventListeners();
        this.updateCartBadge();
    }

    setupEventListeners() {
        // Top bar interactions
        const cartIcon = document.querySelector('.cart-icon');
        const profileIcon = document.querySelector('.profile-icon');
        
        if (cartIcon) {
            cartIcon.addEventListener('click', () => this.showCart());
        }
        
        if (profileIcon) {
            profileIcon.addEventListener('click', () => this.showProfile());
        }

        // Delivery location click
        const deliveryLocation = document.querySelector('.delivery-location');
        if (deliveryLocation) {
            deliveryLocation.addEventListener('click', () => this.changeLocation());
        }

        // Search functionality
        const searchInput = document.querySelector('.search-input');
        const filterBtn = document.querySelector('.filter-btn');
        
        if (searchInput) {
            searchInput.addEventListener('focus', () => this.showSearchSuggestions());
            searchInput.addEventListener('input', (e) => this.handleSearch(e.target.value));
        }
        
        if (filterBtn) {
            filterBtn.addEventListener('click', () => this.showFilters());
        }

        // Deal cards
        document.querySelectorAll('.deal-card').forEach(card => {
            card.addEventListener('click', (e) => this.handleDealClick(e.currentTarget));
        });

        // Category items
        document.querySelectorAll('.category-item').forEach(item => {
            item.addEventListener('click', (e) => this.selectCategory(e.currentTarget));
        });

        // Food cards
        document.querySelectorAll('.food-card').forEach(card => {
            const addBtn = card.querySelector('.add-to-cart-btn');
            const favoriteBtn = card.querySelector('.favorite-btn');
            
            if (addBtn) {
                addBtn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    this.addToCart(e.currentTarget);
                });
            }
            
            if (favoriteBtn) {
                favoriteBtn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    this.toggleFavorite(e.currentTarget);
                });
            }
            
            card.addEventListener('click', () => this.showFoodDetails(card));
        });

        // Navigation items
        document.querySelectorAll('.nav-item').forEach(item => {
            item.addEventListener('click', (e) => this.handleNavigation(e.currentTarget));
        });
    }

    showCart() {
        const cartModal = this.createModal('Your Cart', this.generateCartContent());
        this.showMo