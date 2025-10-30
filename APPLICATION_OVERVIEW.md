# Pocketshelf — Application Overview and Roadmap

Last updated: 2025-10-23

## What is Pocketshelf?
Pocketshelf is a Ruby on Rails 8 application that helps you catalog and track your personal media collections in one place. It currently supports:
- Manga
- Books
- Board games
- Music records

Each collection offers fast item entry, organization, ratings, and notes. Pocketshelf also includes a manga-focused analytics dashboard for insights into your shelf.

## Key Capabilities
- Secure accounts and sessions using Devise (Sign up, Sign in, Sign out)
- Personal libraries per user (your data is scoped to your account)
- CRUD for all media types (create, view, edit, delete)
- Smart, domain-specific fields
  - Manga: title, author, status, rating, price paid, volumes owned/total volumes, current chapter, publication year, condition, format, genre, publisher, ongoing, ISBN, cover image URL, external ID (mal_id), notes
  - Books: title, author, status, rating, notes
  - Board games: title, designer, status, rating, notes
  - Musics: title, artist, status, rating, notes
- Autocomplete assistance to speed up entry
  - Books: title and author
  - Board games: title and designer
  - Musics: title and artist
  - Manga: external search via MangaApiService (connects to an external anime/manga database)
- Manga Stats dashboard (per user)
  - Total manga count, total volumes owned, total estimated value, average rating
  - Breakdown by status (e.g., Reading, Completed, Wishlist, etc.)
  - Breakdown by genre (humanized from enum values)
- Modern, responsive UI built with Tailwind CSS
- PWA-ready scaffold (installable app manifest present but opt-in)

## How It Works (High-level)
- Authentication: Devise handles user registration and sessions. Most library actions require a logged-in user.
- Data scoping: All collection queries are scoped to the current user.
- Domain models:
  - Manga model includes validations, enums (condition, format, genre), and helpful scopes. It also exposes helpers for collection progress and aggregated stats (total value, total volumes, average rating).
  - Book, BoardGame, and Music models represent simpler catalog entries with title/person fields, status, rating, and notes.
- Services: MangaApiService provides an external search endpoint for manga autocomplete.
- Views: Tailwind-powered views include index “shelves”, forms, and a dedicated stats page for manga.
- PWA: A manifest is provided (app/views/pwa/manifest.json.erb). Linking the manifest in the layout and enabling the route makes the app installable.

## Current Navigation (at a glance)
- Home
- Mangas (with a separate Stats page for manga)
- Books
- Board Games
- Musics
- Account actions (Sign In/Up/Out)

## Tech Stack
- Ruby on Rails 8
- Ruby 3.3 (as per typical Rails 8 setups)
- Devise for authentication
- Tailwind CSS for styling (via importmap + Rails asset pipeline)
- Importmap for JavaScript
- PostgreSQL or SQLite (depending on local configuration; Rails standard adapters apply)

## Data & Validation Highlights (Manga)
- Status values include: Plan to Read, Reading, Completed, On Hold, Dropped, Wishlist
- Enums: condition, format, genre
- Numeric validations for rating, price_paid, volumes, and publication year
- Helpful scopes: by_author, by_genre, by_status, reading/completed/wishlist, highly_rated, ongoing/finished_series, recent
- Aggregations: total_value, average_rating, total_volumes
- Helpers: collection_progress_percentage, collection_complete?, average_cost_per_volume

## Privacy & Ownership
- Each user sees only their own data.
- No sharing is enabled by default (a potential future feature).

## Future Features and Roadmap
Here are planned and suggested enhancements that align with the current codebase and common use cases. Items are grouped by theme.

- Cross-cutting improvements
  - Search across all libraries with filters and sorting
  - Bulk import/export (CSV/JSON) per library
  - Tagging and custom collections (e.g., “Favorites”, “For Trade”)
  - Attachments and cover art uploads with Active Storage
  - Dark/light theme toggle and additional accessibility improvements

- Manga enhancements
  - Deeper external integration (e.g., MAL/AniList sync for metadata and cover art)
  - Reading progress tracking per volume/chapter with timeline history
  - Price insights per volume and trend charts
  - Series completion guidance (what volumes are missing)
  - Wishlist price watch and notifications

- Books, Board Games, Musics
  - Add stats dashboards (similar to manga) for each library
  - Domain-specific fields (e.g., ISBN/publisher for books; player counts/playtime for board games; label/year/pressing for musics)
  - External metadata lookups (Open Library, BoardGameGeek, MusicBrainz/Discogs)
  - Better autocomplete powered by external APIs

- Social and collaboration
  - Shareable profiles/shelves (public, private, friends)
  - Recommendations based on your collection
  - Exportable “trade list” or “wish list” pages

- PWA and mobile
  - Enable and tune the PWA (link manifest, add service worker for offline caching)
  - Add install prompts and better iconography
  - Offline-first flows for quick adds; sync when back online

- Quality and operations
  - Seed data and demo mode
  - Expanded test coverage, especially for services and stats
  - Background jobs for API sync and image processing
  - Observability: basic logs/metrics around autocomplete and stats usage

## Getting Started (very short)
- Install Ruby and Bundler
- bundle install
- Set up the database (rails db:create db:migrate)
- Start the server (bin/rails server or bin/dev if using Procfile.dev)

## Optional: Enabling the PWA Manifest
- In app/views/layouts/application.html.erb, uncomment the manifest link tag and ensure the route is enabled for pwa_manifest_path.
- Adjust manifest fields at app/views/pwa/manifest.json.erb.

## License
This repository does not specify a license here. Add one if you plan to open-source the project.
