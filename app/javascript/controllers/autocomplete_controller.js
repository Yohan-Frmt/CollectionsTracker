import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
    static targets = [
        "input",
        "results",
        "loading",
        "coverPreview",
        "coverImage"
    ]

    static values = {
        url: String,
        resourceType: String
    }

    connect() {
        this.debounceTimer = null
        this.selectedIndex = -1
    }

    disconnect() {
        if (this.debounceTimer) clearTimeout(this.debounceTimer);
    }

    search(event) {
        const query = event.target.value.trim();
        this.selectedIndex = -1;
        if (query.length < 2) {
            this.hideResults();
            return;
        }
        if (this.debounceTimer) clearTimeout(this.debounceTimer);
        this.showLoading();
        this.debounceTimer = setTimeout(() => {
            this.fetchResults(query);
        }, 300);
    }

    navigate(event) {
        if (!this.hasResultsTarget) return;
        const items = this.resultsTarget.querySelectorAll('[data-action="click->autocomplete#select"]');
        if (items.length === 0) return;
        switch (event.key) {
            case 'ArrowDown':
                event.preventDefault();
                this.selectedIndex = Math.min(this.selectedIndex + 1, items.length - 1);
                this.highlightItem(items);
                break;
            case 'ArrowUp':
                event.preventDefault();
                this.selectedIndex = Math.max(this.selectedIndex - 1, 0);
                this.highlightItem(items);
                break;
            case 'Enter':
                event.preventDefault();
                if (this.selectedIndex >= 0) items[this.selectedIndex].click();
                break;
            case 'Escape':
                this.hideResults();
                break;
        }
    }

    highlightItem(items) {
        for (const item of items) {
            if (items.indexOf(item) === this.selectedIndex) item.classList.add('bg-blue-50');
            else item.classList.remove('bg-blue-50');
        }
    }

    escapeHtml(text) {
        if (!text) return ''
        const div = document.createElement('div')
        div.textContent = text
        return div.innerHTML
    }

    async fetchResults(query) {
        try {
            const response = await fetch(`${this.urlValue}?query=${encodeURIComponent(query)}`);
            if (!response.ok) throw new Error('Network response was not ok');
            const data = await response.json();
            this.displayResults(data);
        } catch (error) {
            console.error('Autocomplete error:', error);
            this.showError('Erreur lors de la recherche');
        } finally {
            this.hideLoading();
        }
    }

    displayResults(results) {
        if (results.length === 0) {
            this.resultsTarget.innerHTML = `
                <div class="p-4 text-gray-500 text-center">
                  Aucun résultat trouvé
                </div>
            `;
            this.showResults();
            return;
        }

        this.resultsTarget.innerHTML = results.map((item, index) =>
            this.buildResult(item, index)).join('');
        this.showResults();
    }

    buildResult(item, index) {
        const imageUrl = item.cover_image_url || '/placeholder.png';
        const itemData = btoa(encodeURIComponent(JSON.stringify(item)));

        return `
        <div class="flex items-start p-3 hover:bg-gray-50 cursor-pointer border-b last:border-b-0 transition-colors"
        data-action="click->autocomplete#select"
        data-item-index="${index}"
        data-item='${itemData}'>
            <img src="${imageUrl}" 
            alt="${this.escapeHtml(item.title)}" 
            class="w-12 h-16 object-cover rounded mr-3 flex-shrink-0" 
            onerror="this.src='/placeholder.png'" />
            <div class="flex-1 min-w-0">
            <h3 class="font-semibold text-gray-900 truncate">${this.escapeHtml(item.title)}</h3>
            ${this.buildSubtitle(item)}
            ${this.buildMetadata(item)}
        </div>
        </div>
        `;
    }

    buildSubtitle(item) {
        switch (this.resourceTypeValue) {
            case 'music':
                return `<p class="text-sm text-gray-600">${item.artist || 'Artiste inconnu'}</p>`;
            case 'board_game':
                return `<p class="text-sm text-gray-600">${item.designer || 'Designer inconnu'}</p>`;
            case 'manga':
            case 'book':
                return `<p class="text-sm text-gray-600">${item.author || 'Auteur inconnu'}</p>`;
            default:
                return '';
        }
    }

    buildMetadata(item) {
        const metadata = [];

        switch (this.resourceTypeValue) {
            case 'manga':
                if (item.total_volumes) metadata.push(`${item.total_volumes} volumes`);
                if (item.publication_year) metadata.push(`${item.publication_year}`);
                if (item.ongoing !== undefined) {
                    metadata.push(item.ongoing ?
                        '<span class="text-green-600">En cours</span>' :
                        '<span class="text-blue-600">Terminé</span>');
                }
                break;
            case 'music':
                if (item.release_year) metadata.push(`${item.release_year}`);
                if (item.genre) metadata.push(`${item.genre}`);
                if (item.format) metadata.push(item.format.toUpperCase());
                break;
            case 'board_game':
                if (item.publication_year) metadata.push(`${item.publication_year}`);
                if (item.min_players && item.max_players) metadata.push(`${item.min_players}-${item.max_players} joueurs`);
                break;
            case 'book':
                if (item.publication_year) metadata.push(`${item.publication_year}`);
                if (item.pages) metadata.push(`${item.pages} pages`);
                if (item.publisher) metadata.push(item.publisher);
                break;
        }

        if (metadata.length === 0) return '';
        return `
      <div class="flex flex-wrap gap-2 mt-1 text-xs text-gray-500">
        ${metadata.map(m => `<span>${m}</span>`).join('')}
      </div>
    `;
    }

    select(event) {
        const itemElement = event.currentTarget;
        const itemData = itemElement.dataset.item;
        const item = JSON.parse(decodeURIComponent(atob(itemData)));
        this.fillForm(item);
        this.showNotification('✓ Informations chargées');
        this.hideResults();
        this.inputTarget.value = item.title;
    }

    fillForm(item) {
        const formMapping = this.getFormMapping();
        Object.entries(formMapping).forEach(([apiField, formField]) => {
            const input = document.getElementById(formField);
            if (input && item[apiField] !== undefined && item[apiField] !== null) {
                input.value = item[apiField];
                input.dispatchEvent(new Event('change', {bubbles: true}));
            }
        })
        if (item.cover_image_url && this.hasCoverPreviewTarget) {
            this.coverImageTarget.src = item.cover_image_url;
            this.coverPreviewTarget.classList.remove('hidden');
        }
    }

    getFormMapping() {
        const baseId = this.resourceTypeValue;
        const mappings = {
            manga: {
                title: `${baseId}_title`,
                author: `${baseId}_author`,
                total_volumes: `${baseId}_total_volumes`,
                publication_year: `${baseId}_publication_year`,
                publisher: `${baseId}_publisher`,
                ongoing: `${baseId}_ongoing`,
                cover_image_url: `${baseId}_cover_image_url`,
                mal_id: `${baseId}_mal_id`,
                genre: `${baseId}_genre`
            },
            music: {
                title: `${baseId}_title`,
                artist: `${baseId}_artist`,
                release_year: `${baseId}_release_year`,
                genre: `${baseId}_genre`,
                label: `${baseId}_label`,
                catalog_number: `${baseId}_catalog_number`,
                cover_image_url: `${baseId}_cover_image_url`,
                country: `${baseId}_country`,
                discogs_id: `${baseId}_discogs_id`
            },
            board_game: {
                title: `${baseId}_title`,
                designer: `${baseId}_designer`,
                publisher: `${baseId}_publisher`,
                publication_year: `${baseId}_publication_year`,
                min_players: `${baseId}_min_players`,
                max_players: `${baseId}_max_players`,
                min_playtime: `${baseId}_min_playtime`,
                max_playtime: `${baseId}_max_playtime`,
                complexity: `${baseId}_complexity`,
                bgg_rating: `${baseId}_bgg_rating`,
                cover_image_url: `${baseId}_cover_image_url`,
                bgg_id: `${baseId}_bgg_id`
            },
            book: {
                title: `${baseId}_title`,
                author: `${baseId}_author`,
                publication_year: `${baseId}_publication_year`,
                publisher: `${baseId}_publisher`,
                pages: `${baseId}_pages`,
                isbn: `${baseId}_isbn`,
                isbn13: `${baseId}_isbn13`,
                genre: `${baseId}_genre`,
                cover_image_url: `${baseId}_cover_image_url`,
                google_books_id: `${baseId}_google_books_id`
            }
        };

        return mappings[this.resourceTypeValue] || {};
    }

    hideOnClickOutside(event) {
        if (!this.element.contains(event.target)) this.hideResults();
    }

    showResults() {
        this.resultsTarget.classList.remove('hidden');
    }

    hideResults() {
        if (this.hasResultsTarget) this.resultsTarget.classList.add('hidden');
    }

    showLoading() {
        if (this.hasLoadingTarget) this.loadingTarget.classList.remove('hidden');
    }

    hideLoading() {
        if (this.hasLoadingTarget) this.loadingTarget.classList.add('hidden');
    }

    showError(message) {
        if (this.hasResultsTarget) {
            this.resultsTarget.innerHTML = `
        <div class="p-4 text-red-500 text-center">
          ${message}
        </div>
      `;
            this.showResults();
        }
    }

    showNotification(message) {
        const notification = document.createElement('div');
        notification.className = 'fixed top-4 right-4 bg-green-500 text-white px-6 py-3 rounded-lg shadow-lg z-50 animate-fade-in';
        notification.textContent = message;
        document.body.appendChild(notification);
        setTimeout(() => {
            notification.classList.add('animate-fade-out');
            setTimeout(() => notification.remove(), 300);
        }, 2700)
    }
}
