# jekyll-seo-tag names only one author per page: `author`, or else the first of
# `authors`. For a post with several people in `author_keys` (set by authors.rb),
# this makes <meta name="author"> list every name ("A and B", "A, B, and C") and
# the JSON-LD `author` a list with one Person per author.

require "jekyll-seo-tag"

module SigmodSeoAuthors
  def self.people(page, site)
    keys = page["author_keys"]
    return unless keys.is_a?(Array) && keys.size > 1

    authors = site.data["authors"].is_a?(Hash) ? site.data["authors"] : {}
    keys.map { |k| authors[k].is_a?(Hash) ? authors[k] : { "name" => k } }
  end

  module AuthorDrop
    # The authors' _data/authors.yml entries, or nil for a page with one author.
    def people
      return @people if defined? @people

      @people = SigmodSeoAuthors.people(page, site)
    end

    def name
      people ? page["author_names"] : super
    end
    alias_method :to_s, :name

    # A single Twitter handle cannot stand for several people.
    def twitter
      people ? nil : super
    end
  end

  module JSONLDDrop
    def author
      people = page_drop.author.people
      return super unless people

      people.map do |a|
        person = { "@type" => "Person", "name" => a["name"] }
        person["url"] = a["url"] unless a["url"].to_s.empty?
        person
      end
    end
  end
end

Jekyll::SeoTag::AuthorDrop.prepend(SigmodSeoAuthors::AuthorDrop)
Jekyll::SeoTag::JSONLDDrop.prepend(SigmodSeoAuthors::JSONLDDrop)
