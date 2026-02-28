// Go Tawi Application - Service Management & HomeScreen functionality

/**
 * Global Service State Management
 * Manages switching between Food Delivery and Ride Hailing services
 */
window.GoTawi = {
    currentService: localStorage.getItem('goTawi_service') || 'food',
    
    // Service configuration
    services: {
        food: {
            name: 'Food Delivery',
            searchPlaceholder: 'Search for food, restaurants...',
            locationLabel: 'Deliver to'
        },
        ride: {
            name: 'Ride Hailing', 
            searchPlaceholder: 'Where to?',
            locationLabel: 'Pick up from'
        }
    },
    
    // Switch service
    switchService(service) {
        if (this.services[service]) {
            this.currentService = service;
            localStorage.setItem('goTawi_service', service);
            this.updateUI();
        }
    },
    
    // Update UI based on current service
    updateUI() {
        const serviceConfig = this.services[this.currentService];
        
        // Update search placeholder
        const searchInput = document.querySelector('.search-input');
        if (searchInput) {
            searchInput.placeholder = serviceConfig.searchPlaceholder;
            
            // Update search behavior based on service
            if (this.currentService === 'ride') {
                searchInput.onclick = () => window.location.href = 'pages/ride-booking.html';
            } else {
                searchInput.onclick = () => window.location.href = 'pages/search.html';
            }
        }
        
        // Update location label
        const locationLabel = document.querySelector('.location-label');
        if (locationLabel) {
            locationLabel.textContent = serviceConfig.locationLabel;
        }
        
        // Update service selector buttons
        document.querySelectorAll('.service-btn').forEach(btn => {
            btn.classList.toggle('active', btn.dataset.service === this.currentService);
        });
        
        // Toggle content visibility
        this.toggleContent();
    },
    
    // Toggle between food and ride content
    toggleContent() {
        const foodContent = document.getElementById('foodContent');
        const rideContent = document.getElementById('rideContent');
        
        if (this.currentService === 'food') {
            if (foodContent) foodContent.style.display = '';
            if (rideContent) rideContent.style.display = 'none';
        } else {
            if (foodContent) foodContent.style.display = 'none';
            if (rideContent) rideContent.style.display = '';
        }
    }
};

// Go Tawi HomeScreen functionality
class GoTawiApp {
    constructor() {
        this.cart = [];
        this.favorites = new Set();
        this.activeCategory = null;
        
        this.init();
    }

    init() {
        this.setupServiceSelector();
        this.setupEventListeners();
        this.updateCartBadge();
        
        // Initialize service state
        window.GoTawi.updateUI();
    }
    
    setupServiceSelector() {
        // Service selector event listeners
        document.querySelectorAll('.service-btn').forEach(btn => {
            btn.addEventListener('click', (e) => {
                e.preventDefault();
                const service = btn.dataset.service;
                window.GoTawi.switchService(service);
            });
        });
        
        // Initialize navigation state management
        this.setupNavigationState();
    }
    
    setupNavigationState() {
        // Enhanced navigation state management for 5-tab system
        const currentPath = window.location.pathname;
        const navItems = document.querySelectorAll('.nav-item');
        
        // Update active state based on current page
        navItems.forEach(item => {
            item.classList.remove('active');
            
            // Check if this nav item corresponds to current page
            const onclick = item.getAttribute('onclick');
            if (onclick) {
                const targetPage = onclick.match(/'([^']+)'/)?.[1];
                if (targetPage && currentPath.includes(targetPage.split('/').pop().split('.')[0])) {
                    item.classList.add('active');
                }
            }
        });
        
        // Special handling for index.html (home page)
        if (currentPath.endsWith('index.html') || currentPath.endsWith('/')) {
            const homeItem = document.querySelector('.nav-item:first-child');
            if (homeItem) homeItem.classList.add('active');
        }
        
        // Add ride booking navigation handler
        this.handleRideNavigation();
    }
    
    handleRideNavigation() {
        // Handle navigation to ride booking page (placeholder until page is created)
        document.querySelectorAll('.nav-item').forEach(item => {
            const onclick = item.getAttribute('onclick');
            if (onclick && onclick.includes('ride-booking.html')) {
                item.addEventListener('click', (e) => {
                    e.preventDefault();
                    // For now, show a placeholder message
                    this.showComingSoonMessage('Ride booking');
                });
            }
        });
    }
    
    showComingSoonMessage(feature) {
        // Temporary function to show coming soon message
        const message = document.createElement('div');
        message.innerHTML = `
            <div style="
                position: fixed;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                background: white;
                padding: 20px;
                border-radius: 16px;
                box-shadow: 0 8px 32px rgba(0,0,0,0.15);
                z-index: 10000;
                text-align: center;
            ">
                <h3 style="margin: 0 0 10px; color: var(--evergreen);">${feature} Coming Soon!</h3>
                <p style="margin: 0 0 15px; color: #666;">This feature will be available in Phase 2.</p>
                <button onclick="this.parentElement.parentElement.remove()" style="
                    background: var(--turf-green);
                    color: white;
                    border: none;
                    padding: 8px 16px;
                    border-radius: 8px;
                    cursor: pointer;
                ">Got it</button>
            </div>
        `;
        document.body.appendChild(message);
        
        // Auto-remove after 3 seconds
        setTimeout(() => {
            if (message.parentElement) {
                message.remove();
            }
        }, 3000);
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
        const filterBtn = document.querySelector('.filter-button');
        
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
        
        // Ride service event listeners
        this.setupRideEventListeners();
    }
    
    setupRideEventListeners() {
        // Quick action cards
        document.querySelectorAll('.quick-action-card').forEach(card => {
            card.addEventListener('click', (e) => this.handleQuickAction(e.currentTarget));
        });

        // Vehicle selection cards
        document.querySelectorAll('.vehicle-card').forEach(card => {
            card.addEventListener('click', (e) => this.selectVehicle(e.currentTarget));
        });

        // Recent destination items
        document.querySelectorAll('.destination-item').forEach(item => {
            item.addEventListener('click