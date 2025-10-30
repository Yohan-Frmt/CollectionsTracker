class MangaApiService
  include HTTParty

  base_uri "https://api.jikan.moe/v4"

  def self.search(title)
    response = get("/manga", query: {q: title, limit: 10})
    return [] unless response.success?
    data = response.parsed_response&.dig('data')
    return [] unless data.is_a?(Array)
    data.map do |manga|
      {
        title: manga['title'],
        author: extract_author(manga),
        total_volumes: manga['volumes'],
        publication_year: extract_year(manga),
        genre: extract_primary_genre(manga['genres']),
        ongoing: manga['status'] == 'Publishing',
        cover_image_url: extract_cover_image(manga),
        synopsis: manga['synopsis'],
        mal_id: manga['mal_id']
      }
    end
  rescue => e
    Rails.logger.error("Manga API Search Error: #{e.message}")
    []
  end

  def self.find_by_id(mal_id)
    response = get("/manga/#{mal_id}")
    return nil unless response.success?
    manga = response.parsed_response&.dig('data')
    return nil unless manga
    {
      title: manga['title'],
      author: extract_author(manga),
      total_volumes: manga['volumes'],
      publication_year: extract_year(manga),
      genre: extract_primary_genre(manga['genres']),
      ongoing: manga['status'] == 'Publishing',
      cover_image_url: extract_cover_image(manga),
      synopsis: manga['synopsis']
    }
  rescue => e
    Rails.logger.error("Manga API Find Error: #{e.message}")
    nil
  end

  private
  def self.extract_author(manga)
    authors = manga['authors']
    return nil unless authors.is_a?(Array) && authors.any?
    authors.first&.dig('name')
  end

  def self.extract_year(manga)
    published = manga['published']
    return nil unless published.is_a?(Hash)

    from_date = published['from']
    return nil unless from_date.is_a?(String)

    from_date.split('-').first&.to_i
  end

  def self.extract_cover_image(manga)
    images = manga['images']
    return nil unless images.is_a?(Hash)

    jpg = images['jpg']
    return nil unless jpg.is_a?(Hash)

    jpg['large_image_url'] || jpg['image_url']
  end
  def self.extract_primary_genre(genres)
    return nil if genres.blank?

    genre_map = {
      "Shounen" => "shonen",
      "Shoujo" => "shojo",
      "Seinen" => "seinen",
      "Josei" => "josei",
      "Action" => "action",
      "Adventure" => "adventure",
      "Romance" => "romance",
      "Comedy" => "comedy",
      "Fantasy" => "fantasy",
      "Horror" => "horror",
      "Mystery" => "mystery",
      "Sci-Fi" => "sci_fi",
      "Slice of Life" => "slice_of_life",
      "Sports" => "sports",
      "Supernatural" => "supernatural",
      "Psychological" => "psychological",
      "Mecha" => "mecha",
      "Isekai" => "isekai"
    }

    genres.each do |genre|
      mapped = genre_map[genre["name"]]
      return mapped if mapped
    end

    nil
  end
end
