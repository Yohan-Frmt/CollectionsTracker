import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["items", "rows"]

    connect() {
        this._onResize = this._debounce(() => this.reflow(), 100)
        window.addEventListener("resize", this._onResize)
        requestAnimationFrame(() => this.reflow())
    }

    disconnect() {
        window.removeEventListener("resize", this._onResize)
    }

    reflow() {
        if (!this.hasItemsTarget || !this.hasRowsTarget) return
        const spines = Array.from(this.itemsTarget.children)
        spines.forEach((s) => s.classList.remove("spine-bookend-right"))
        this.rowsTarget.innerHTML = ""
        if (spines.length === 0) return
        const rows = []
        const createRow = () => {
            const row = document.createElement("div")
            row.className = "shelf-row relative"
            const wood = document.createElement("div")
            wood.className = "shelf-wood"
            wood.setAttribute("aria-hidden", "true")
            row.appendChild(wood)
            const content = document.createElement("div")
            content.className = "shelf-content flex flex-row flex-nowrap items-end overflow-y-visible no-scrollbar px-4 pt-6"
            row.appendChild(content)
            this.rowsTarget.appendChild(row)
            const rowObj = { row, content, used: 0, spines: [] }
            rows.push(rowObj)
            return rowObj
        }
        let current = createRow()
        let maxWidth = current.content.clientWidth
        spines.forEach((spine) => {
            current.content.appendChild(spine)
            const rect = spine.getBoundingClientRect()
            const width = Math.ceil(rect.width)
            if (current.used > 0 && current.used + width > maxWidth) {
                current = createRow()
                maxWidth = current.content.clientWidth
                current.content.appendChild(spine)
                current.used += Math.ceil(spine.getBoundingClientRect().width)
                current.spines.push(spine)
            } else {
                current.used += width
                current.spines.push(spine)
            }
        })

        // After layout, mark bookend only on the last row (and only if not full)
        const GAP_THRESHOLD = 24 // px; treat rows with at least this free space as not full
        const lastRow = rows[rows.length - 1]
        if (lastRow && lastRow.spines.length > 0) {
            const gap = lastRow.content.clientWidth - lastRow.used
            if (gap > GAP_THRESHOLD) {
                const last = lastRow.spines[lastRow.spines.length - 1]
                last.classList.add("spine-bookend-right")
            }
        }
    }

    async open(event) {
        if (event && typeof event.preventDefault === "function") event.preventDefault()
        const spine = event?.currentTarget?.closest('.spine') || null
        if (!spine) return

        // Avoid multiple overlays
        if (this._overlayEl) return

        spine.classList.add('opening')
        this._openSpine = spine

        const { title, author, status, rating, notes, editUrl, viewUrl, coverUrl } = spine.dataset

        // Overlay
        const overlay = document.createElement('div')
        overlay.className = 'fixed inset-0 z-50 flex items-center justify-center bg-black/60 book-overlay'

        // Dialog
        const dialog = document.createElement('div')
        dialog.className = 'relative bg-gray-900 border border-gray-700 rounded-xl shadow-2xl w-[92vw] max-w-4xl mx-4'

        // Close button
        const closeBtn = document.createElement('button')
        closeBtn.type = 'button'
        closeBtn.className = 'absolute top-3 right-3 text-gray-300 hover:text-white bg-gray-800/60 hover:bg-gray-700/70 border border-gray-700 rounded-md px-2 py-1 text-sm'
        closeBtn.textContent = 'Close'

        // Content layout
        const content = document.createElement('div')
        content.className = 'grid grid-cols-1 md:grid-cols-[220px_1fr] gap-6 p-6'

        // Cover
        const coverWrap = document.createElement('div')
        coverWrap.className = 'rounded-md overflow-hidden bg-gray-800 border border-gray-700 aspect-[2/3]'

        if (coverUrl) {
            const img = document.createElement('img')
            img.src = coverUrl
            img.alt = title || 'Cover'
            img.className = 'book-cover-img w-full h-full object-cover'
            coverWrap.appendChild(img)
        } else {
            const placeholder = document.createElement('div')
            placeholder.className = 'w-full h-full flex items-center justify-center text-gray-400 bg-gradient-to-br from-gray-800 to-gray-700'
            placeholder.textContent = 'No cover'
            coverWrap.appendChild(placeholder)
        }

        // Info
        const info = document.createElement('div')
        info.className = 'space-y-3'

        const titleEl = document.createElement('h2')
        titleEl.className = 'text-xl font-bold text-white'
        titleEl.textContent = title || 'Untitled'

        if (author) {
            const authorEl = document.createElement('div')
            authorEl.className = 'text-gray-300'
            authorEl.textContent = `by ${author}`
            info.appendChild(authorEl)
        }

        if (status) {
            const statusEl = document.createElement('div')
            statusEl.className = 'text-sm text-gray-400'
            statusEl.textContent = `Status: ${status}`
            info.appendChild(statusEl)
        }

        if (rating) {
            const ratingEl = document.createElement('div')
            ratingEl.className = 'text-sm text-gray-400'
            ratingEl.textContent = `Rating: ${rating}/5 ⭐`
            info.appendChild(ratingEl)
        }

        if (notes) {
            const notesEl = document.createElement('p')
            notesEl.className = 'text-gray-300 whitespace-pre-wrap'
            notesEl.textContent = notes
            info.appendChild(notesEl)
        }

        const actions = document.createElement('div')
        actions.className = 'pt-2 flex flex-wrap gap-3'

        if (viewUrl) {
            const viewLink = document.createElement('a')
            viewLink.href = viewUrl
            viewLink.className = 'action-chip'
            viewLink.textContent = 'View details'
            actions.appendChild(viewLink)
        }

        if (editUrl) {
            const editLink = document.createElement('a')
            editLink.href = editUrl
            editLink.className = 'action-chip'
            editLink.textContent = 'Edit'
            actions.appendChild(editLink)
        }

        info.prepend(titleEl)

        content.appendChild(coverWrap)
        content.appendChild(info)

        dialog.appendChild(closeBtn)
        dialog.appendChild(content)

        overlay.appendChild(dialog)

        // Event handlers for closing
        const onBackdropClick = (e) => {
            if (e.target === overlay) this._closeOverlay()
        }
        const onKeyDown = (e) => {
            if (e.key === 'Escape') this._closeOverlay()
        }

        overlay.addEventListener('click', onBackdropClick)
        document.addEventListener('keydown', onKeyDown)
        closeBtn.addEventListener('click', () => this._closeOverlay())

        // Keep references for cleanup
        this._overlayEl = overlay
        this._overlayHandlers = { onBackdropClick, onKeyDown }

        document.body.appendChild(overlay)
    }

    _closeOverlay() {
        this._cleanupOverlay()
        if (this._openSpine) {
            this._openSpine.classList.remove('opening')
            this._openSpine = null
        }
    }

    _cleanupOverlay() {
        if (this._overlayEl) {
            const { onBackdropClick, onKeyDown } = this._overlayHandlers || {}
            if (onBackdropClick) this._overlayEl.removeEventListener('click', onBackdropClick)
            if (onKeyDown) document.removeEventListener('keydown', onKeyDown)
            this._overlayEl.remove()
            this._overlayEl = null
            this._overlayHandlers = null
        }
    }

    _debounce(fn, wait = 150) {
        let t
        return (...args) => {
            clearTimeout(t)
            t = setTimeout(() => fn.apply(this, args), wait)
        }
    }
}